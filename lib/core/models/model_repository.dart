import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

import '../errors/exceptions/model_exception.dart';
import '../errors/mappers/exception_to_failure_mapper.dart';
import '../errors/result/result.dart';
import 'model_manifest.dart';
import 'model_manifest_source.dart';

enum ModelStatus { notInstalled, updateAvailable, upToDate }

class ModelCheck {
  const ModelCheck(this.status, this.manifest);

  final ModelStatus status;
  final ModelManifest manifest;
}

class ModelRepository {
  ModelRepository({
    required this._source,
    required this._dio,
    required this._root,
  });

  final ModelManifestSource _source;
  final Dio _dio;
  final Future<Directory> Function() _root;

  Future<Result<ModelCheck>> check(String modelId) => _guard(() async {
    final manifest = await _source.fetch(modelId);
    final installed = await _installed(modelId);
    final status = installed == null
        ? ModelStatus.notInstalled
        : installed['sha256'] == manifest.sha256 &&
              installed['version'] == manifest.version
        ? ModelStatus.upToDate
        : ModelStatus.updateAvailable;
    return ModelCheck(status, manifest);
  });

  /// Works offline. Null when no complete model is on the device
  Future<String?> installedPath(String modelId) async =>
      (await _installed(modelId))?['path'] as String?;

  /// The old version stays usable until the new one is verified
  Future<Result<String>> install(
    ModelManifest manifest, {
    required void Function(double progress) onProgress,
    CancelToken? cancel,
  }) => _guard(() async {
    final dir = await _dirOf(manifest.id);
    await dir.create(recursive: true);
    final target = File(
      '${dir.path}/${manifest.version}-${manifest.sha256}.onnx',
    );
    final part = File('${target.path}.part');
    try {
      await _dio.download(
        manifest.url.toString(),
        part.path,
        cancelToken: cancel,
        onReceiveProgress: (received, _) =>
            onProgress((received / manifest.sizeBytes).clamp(0.0, 1.0)),
      );
      if (await part.length() != manifest.sizeBytes ||
          await _hash(part.path) != manifest.sha256) {
        throw const ModelException(message: 'Model checksum mismatch');
      }
      await part.rename(target.path);
    } finally {
      if (await part.exists()) await part.delete();
    }

    final record = File('${dir.path}/installed.json');
    final temp = File('${record.path}.tmp');
    await temp.writeAsString(
      jsonEncode({
        'version': manifest.version,
        'sha256': manifest.sha256,
        'size': manifest.sizeBytes,
        'file': target.uri.pathSegments.last,
      }),
      flush: true,
    );
    await temp.rename(record.path);

    await for (final entry in dir.list()) {
      final name = entry.uri.pathSegments.last;
      if (name.endsWith('.onnx') && name != target.uri.pathSegments.last) {
        await entry.delete();
      }
    }
    return target.path;
  });

  static Future<String> _hash(String path) => Isolate.run(
    () async => (await sha256.bind(File(path).openRead()).first).toString(),
  );

  Future<Directory> _dirOf(String modelId) async =>
      Directory('${(await _root()).path}/models/$modelId');

  Future<Map<String, Object?>?> _installed(String modelId) async {
    final dir = await _dirOf(modelId);
    final record = File('${dir.path}/installed.json');
    if (!await record.exists()) return null;
    try {
      final json = jsonDecode(await record.readAsString());
      if (json is! Map<String, dynamic>) return null;
      final file = File('${dir.path}/${json['file']}');
      if (!await file.exists() || await file.length() != json['size']) {
        return null;
      }
      return {...json, 'path': file.path};
    } on FormatException {
      return null;
    }
  }

  Future<Result<T>> _guard<T>(Future<T> Function() run) async {
    try {
      return ResultSuccess(await run());
    } catch (error) {
      return ResultFailure(const ExceptionToFailureMapper().map(error));
    }
  }
}
