import 'dart:io';

import 'package:baseer/core/errors/failures/model_failure.dart';
import 'package:baseer/core/models/bundled/bundled_asset_installer.dart';
import 'package:baseer/core/models/bundled/bundled_install_result.dart';
import 'package:baseer/core/models/bundled/bundled_model_specs.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_bundled_channel.dart';

const _bigModels = [BundledModelSpecs.piper, BundledModelSpecs.voice];

void main() {
  late Directory root;
  setUp(() async => root = await Directory.systemTemp.createTemp('hash_test'));
  tearDown(() => root.delete(recursive: true));

  test('a changed speech model is refused before anything loads it', () async {
    for (final spec in _bigModels) {
      final installer = BundledAssetInstaller(
        spec: spec.withRoot(() async => root),
        channel: FakeBundledChannel(
          requiredFile: spec.requiredFile,
          version: 'v1',
        ),
      );

      expect(
        await installer.ensureInstalled(),
        const BundledInstallFailed(ModelFailure()),
      );
      expect(
        Directory('${root.path}/${spec.targetSubfolder}').existsSync(),
        isFalse,
      );
    }
  });

  test('the right hash installs the speech model', () async {
    for (final spec in _bigModels) {
      final installer = BundledAssetInstaller(
        spec: spec.withRoot(() async => root),
        channel: FakeBundledChannel(
          requiredFile: spec.requiredFile,
          version: 'v1',
        ),
        hasher: (_) async => spec.expectedHash!,
      );

      expect(await installer.ensureInstalled(), const BundledInstalled());
    }
  });
}
