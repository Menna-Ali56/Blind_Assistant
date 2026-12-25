import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

import '../errors/exceptions/model_exception.dart';
import '../errors/mappers/exception_to_failure_mapper.dart';
import '../errors/result/result.dart';
import 'installed_models.dart';
import 'manifest_signature.dart';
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
    this._signature = const PlatformManifestSignature(),
  });

  final ModelManifestSource _source;
  final Dio _dio;
  final Future<Directory> Function() _root;
  final ManifestSignature _signature;

  Future<Result<ModelCheck>> check(String modelId) => _guard(() async {
    final manifest = await _source.fetch(modelId);
    final installed = await _installed(modelId);
    final status = await installed.path() == null
        ? ModelStatus.notInstalled
        : await installed.holds(manifest)
        ? ModelStatus.upToDate
        : ModelStatus.updateAvailable;
    return ModelCheck(status, manifest);
  });

  /// Works offline. Null when no complete model is on the device
  Future<String?> installedPath(String modelId) async =>
      (await _installed(modelId)).path();

  /// The downloaded model with its hash, null without one
  Future<InstalledModel?> installed(String modelId) async =>
      (await _installed(modelId)).model();

  /// Leaves the downloaded model and uses the one inside the app
  Future<Result<void>> useBundled(String modelId) =>
      _guard(() async => (await _installed(modelId)).forget());

  /// Goes back to the version before the last update
  Future<Result<String>> rollback(String modelId) => _guard(
    () async =>
        await (await _installed(modelId)).rollback() ??
        (throw const ModelException(message: 'No older model version')),
  );

  /// The old version stays usable until the new one is verified, and is kept
  /// after it for a rollback
  Future<Result<String>> install(
    ModelManifest manifest, {
    required void Function(double progress) onProgress,
    CancelToken? cancel,
  }) => _guard(() async {
    if (!await _signature.isValid(manifest)) {
      throw const ModelException(message: 'Model signature is not valid');
    }
    final dir = await _dirOf(manifest.id);
    await dir.create(recursive: true);
    final target = File(
      '${dir.path}/${manifest.version}-${manifest.sha256}$modelFileEnd',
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
    await InstalledModels(dir).use(manifest, target);
    return target.path;
  });

  static Future<String> _hash(String path) => Isolate.run(
    () async => (await sha256.bind(File(path).openRead()).first).toString(),
  );

  Future<Directory> _dirOf(String modelId) async =>
      Directory('${(await _root()).path}/models/$modelId');

  Future<InstalledModels> _installed(String modelId) async =>
      InstalledModels(await _dirOf(modelId));

  Future<Result<T>> _guard<T>(Future<T> Function() run) async {
    try {
      return ResultSuccess(await run());
    } catch (error) {
      return ResultFailure(const ExceptionToFailureMapper().map(error));
    }
  }
}
