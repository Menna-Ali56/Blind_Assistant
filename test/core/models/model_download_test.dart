import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:baseer/core/errors/failures/failures.dart';
import 'package:baseer/core/errors/result/result.dart';
import 'package:baseer/core/models/manifest_signature.dart';
import 'package:baseer/core/models/model_download_cubit.dart';
import 'package:baseer/core/models/model_manifest.dart';
import 'package:baseer/core/models/model_manifest_source.dart';
import 'package:baseer/core/models/model_repository.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeSource implements ModelManifestSource {
  late ModelManifest manifest;

  @override
  Future<ModelManifest> fetch(String modelId) async => manifest;
}

class FakeSignature implements ManifestSignature {
  bool valid = true;

  @override
  Future<bool> isValid(ModelManifest manifest) async => valid;
}

class FakeAdapter implements HttpClientAdapter {
  List<int> bytes = [];
  int status = 200;

  Map<String, List<String>> headers = {};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromBytes(bytes, status, headers: headers);

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> jsonFor(List<int> bytes, {String version = '1.0.0'}) => {
  'id': 'currency',
  'version': version,
  'url': 'https://example.com/currency.onnx',
  'sha256': sha256.convert(bytes).toString(),
  'size': bytes.length,
};

ModelManifest manifestFor(List<int> bytes, {String version = '1.0.0'}) =>
    ModelManifest.fromJson(jsonFor(bytes, version: version));

T data<T>(Result<T> result) => result.fold(
  onSuccess: (value) => value,
  onFailure: (failure) => fail('unexpected failure: ${failure.code}'),
);

Failure failureOf<T>(Result<T> result) => result.fold(
  onSuccess: (_) => fail('expected a failure'),
  onFailure: (failure) => failure,
);

void main() {
  final v1 = utf8.encode('model version one');
  final v2 = utf8.encode('model version two, longer');

  late Directory root;
  late FakeSource source;
  late FakeAdapter adapter;
  late ModelRepository repository;
  late FakeSignature signature;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('models_test');
    source = FakeSource()..manifest = manifestFor(v1);
    adapter = FakeAdapter()..bytes = v1;
    signature = FakeSignature();
    repository = ModelRepository(
      source: source,
      dio: Dio()..httpClientAdapter = adapter,
      root: () async => root,
      signature: signature,
    );
  });

  tearDown(() => root.delete(recursive: true));

  Future<Result<String>> install({CancelToken? cancel}) =>
      repository.install(source.manifest, onProgress: (_) {}, cancel: cancel);

  Future<ModelStatus> status() async =>
      data(await repository.check('currency')).status;

  group('manifest', () {
    final bad = <String, Object?>{
      'id': '../evil',
      'version': '1/2',
      'url': 'http://example.com/a.onnx',
      'sha256': 'abc',
      'size': 0,
    };
    for (final entry in bad.entries) {
      test('rejects a bad ${entry.key}', () {
        expect(
          () =>
              ModelManifest.fromJson({...jsonFor(v1), entry.key: entry.value}),
          throwsException,
        );
      });
    }
  });

  group('static manifest source', () {
    Future<ModelManifest> load(String body) {
      final plain = FakeAdapter()
        ..bytes = utf8.encode(body)
        ..headers = {
          Headers.contentTypeHeader: ['text/plain; charset=utf-8'],
        };
      return StaticManifestSource(
        Dio()..httpClientAdapter = plain,
        'https://example.com/m.json',
      ).fetch('currency');
    }

    test('reads JSON served as text/plain', () async {
      final manifest = await load(
        jsonEncode({
          'models': [jsonFor(v1)],
        }),
      );
      expect(manifest.id, 'currency');
      expect(manifest.sizeBytes, v1.length);
    });

    test('invalid JSON is a model error', () {
      expect(load('not json'), throwsA(isA<Exception>()));
    });

    test('unknown model id is a model error', () {
      expect(load('{"models": []}'), throwsA(isA<Exception>()));
    });
  });

  group('repository', () {
    test('installs and reports up to date', () async {
      expect(await status(), ModelStatus.notInstalled);
      var progress = 0.0;
      final path = data(
        await repository.install(
          source.manifest,
          onProgress: (value) => progress = value,
        ),
      );
      expect(await File(path).readAsBytes(), v1);
      expect(progress, 1.0);
      expect(await status(), ModelStatus.upToDate);
      expect(await repository.installedPath('currency'), isNotNull);
    });

    test('two updates keep only the version before the last', () async {
      final oldPath = data(await install());
      source.manifest = manifestFor(v2, version: '2.0.0');
      adapter.bytes = v2;
      expect(await status(), ModelStatus.updateAvailable);

      final newPath = data(await install());
      expect(await File(newPath).readAsBytes(), v2);
      expect(await File(oldPath).exists(), isTrue);

      final v3 = utf8.encode('model version three');
      source.manifest = manifestFor(v3, version: '3.0.0');
      adapter.bytes = v3;
      data(await install());
      expect(await File(newPath).exists(), isTrue);
      expect(await File(oldPath).exists(), isFalse);
    });

    test('corrupted update keeps the old version', () async {
      final oldPath = data(await install());
      source.manifest = manifestFor(v2, version: '2.0.0');
      // same size, different content, so only the hash can catch it
      adapter.bytes = List.filled(v2.length, 0);

      expect(failureOf(await install()), isA<ModelFailure>());
      expect(await File(oldPath).readAsBytes(), v1);
      expect(await status(), ModelStatus.updateAvailable);
      final leftovers = root
          .listSync(recursive: true)
          .where((entry) => entry.path.endsWith('.part'));
      expect(leftovers, isEmpty);
    });

    test('incomplete file is rejected', () async {
      adapter.bytes = v1.sublist(0, 3);
      expect(failureOf(await install()), isA<ModelFailure>());
      expect(await repository.installedPath('currency'), isNull);
    });

    test('server error installs nothing', () async {
      adapter.status = 404;
      expect(failureOf(await install()), isA<ServerFailure>());
      expect(await repository.installedPath('currency'), isNull);
    });

    test('cancel returns a cancelled failure', () async {
      final cancel = CancelToken()..cancel();
      expect(failureOf(await install(cancel: cancel)), isA<CancelledFailure>());
      expect(await repository.installedPath('currency'), isNull);
    });

    test('a deleted model file counts as not installed', () async {
      await File(data(await install())).delete();
      expect(await status(), ModelStatus.notInstalled);
    });
  });

  group('signature and rollback', () {
    test('a manifest without a valid signature installs nothing', () async {
      signature.valid = false;
      expect(failureOf(await install()), isA<ModelFailure>());
      expect(await repository.installedPath('currency'), isNull);
    });

    test('the version before an update can be used again', () async {
      final first = data(await install());
      adapter.bytes = v2;
      source.manifest = manifestFor(v2, version: '2.0.0');
      final second = data(await install());
      expect(await repository.installedPath('currency'), second);

      expect(data(await repository.rollback('currency')), first);
      expect(await File(first).readAsBytes(), v1);
      expect(await File(second).exists(), isFalse);
      expect(await status(), ModelStatus.updateAvailable);
      expect(failureOf(await repository.rollback('currency')).code, 'model');
    });

    test('without a key in the build no signature is valid', () async {
      const check = PlatformManifestSignature(publicKey: '');
      expect(await check.isValid(manifestFor(v1)), isFalse);
    });
  });

  group('cubit', () {
    test('check then download ends ready', () async {
      final cubit = ModelDownloadCubit(repository, 'currency');
      await cubit.check();
      expect(cubit.state.stage, ModelStage.available);
      await cubit.download();
      expect(cubit.state.stage, ModelStage.ready);
      await cubit.close();
    });

    test('bad download ends failed', () async {
      adapter.bytes = [1];
      final cubit = ModelDownloadCubit(repository, 'currency');
      await cubit.check();
      await cubit.download();
      expect(cubit.state.stage, ModelStage.failed);
      expect(cubit.state.failure, isA<ModelFailure>());
      await cubit.close();
    });
  });
}
