import 'dart:convert';
import 'dart:io';

import 'package:baseer/core/models/bundled/verified_model_file.dart';
import 'package:baseer/core/models/model_manifest.dart';
import 'package:baseer/core/models/model_repository.dart';
import 'package:baseer/core/models/model_updates.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../network/fake_connectivity_monitor.dart';
import 'model_download_test.dart' show FakeAdapter, FakeSignature, FakeSource;

const String modelId = 'currency';

void main() {
  final bundled = utf8.encode('model inside the app');
  final newer = utf8.encode('a newer model');
  final bundledHash = sha256.convert(bundled).toString();

  late Directory root;
  late FakeSource source;
  late FakeAdapter adapter;
  late FakeSignature signature;
  late ModelRepository repository;
  late FakeConnectivityMonitor network;

  ModelManifest listed(List<int> bytes, String version) =>
      ModelManifest.fromJson({
        'id': modelId,
        'version': version,
        'url': 'https://example.com/$version.onnx',
        'sha256': sha256.convert(bytes).toString(),
        'size': bytes.length,
      });

  setUp(() async {
    root = await Directory.systemTemp.createTemp('updates_test');
    await Directory('${root.path}/bundled').create();
    await File('${root.path}/bundled/note.onnx').writeAsBytes(bundled);
    source = FakeSource()..manifest = listed(newer, '2.0.0');
    adapter = FakeAdapter()..bytes = newer;
    signature = FakeSignature();
    network = FakeConnectivityMonitor(initialOnline: true);
    repository = ModelRepository(
      source: source,
      dio: Dio()..httpClientAdapter = adapter,
      root: () async => root,
      signature: signature,
    );
  });

  tearDown(() => root.delete(recursive: true));

  Future<void> oneStart() async {
    final updates = ModelUpdates(
      repository: repository,
      connectivity: network,
      bundled: {modelId: bundledHash},
    );
    await updates.start();
    await updates.stop();
  }

  Future<List<int>> usedModel() async {
    final file = VerifiedModelFile(
      folder: () async => root,
      subfolder: 'bundled',
      fileName: 'note.onnx',
      expectedHash: bundledHash,
      updated: () => repository.installed(modelId),
    );
    return File((await file.readyPath())!).readAsBytes();
  }

  test('a downloaded model is used in place of the bundled one', () async {
    expect(await usedModel(), bundled);
    await oneStart();
    expect(await usedModel(), newer);
  });

  test('a damaged download leaves the bundled model in use', () async {
    await oneStart();
    final path = (await repository.installed(modelId))!.path;
    await File(path).writeAsBytes(List.filled(newer.length, 0));
    expect(await usedModel(), bundled);
  });

  test('a list without a valid signature changes nothing', () async {
    signature.valid = false;
    await oneStart();
    expect(await usedModel(), bundled);
  });

  test('nothing is downloaded on a network that costs money', () async {
    network.setOnline(false);
    await oneStart();
    expect(await usedModel(), bundled);
  });

  test('the download starts when a free network comes later', () async {
    network.setOnline(false);
    final updates = ModelUpdates(
      repository: repository,
      connectivity: network,
      bundled: {modelId: bundledHash},
    );
    await updates.start();
    network.setOnline(true);
    while (await repository.installed(modelId) == null) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    await updates.stop();
    expect(await usedModel(), newer);
  });

  test('listing the bundled model again leaves the download', () async {
    await oneStart();
    source.manifest = listed(bundled, '1.0.0');
    await oneStart();
    expect(await usedModel(), bundled);
    await oneStart();
    expect(await Directory('${root.path}/models/$modelId').exists(), isFalse);
  });
}
