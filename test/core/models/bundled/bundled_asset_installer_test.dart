import 'dart:io';

import 'package:baseer/core/errors/failures/model_failure.dart';
import 'package:baseer/core/errors/failures/storage_failure.dart';
import 'package:baseer/core/models/bundled/bundled_asset_installer.dart';
import 'package:baseer/core/models/bundled/bundled_install_result.dart';
import 'package:baseer/core/models/bundled/bundled_model_specs.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_bundled_channel.dart';

void main() {
  for (final base in [
    BundledModelSpecs.piper,
    BundledModelSpecs.voice,
    BundledModelSpecs.vision,
  ]) {
    test(
      'installs skips updates and handles errors for ${base.assetFolder}',
      () async {
        final root = await Directory.systemTemp.createTemp('bundled_test');
        addTearDown(() async {
          if (root.existsSync()) await root.delete(recursive: true);
        });
        final channel = FakeBundledChannel(
          requiredFile: base.requiredFile,
          version: 'hash-a',
        );
        final logger = CountingErrorLogger();
        final installer = BundledAssetInstaller(
          spec: specWithRoot(base, root),
          channel: channel,
          logger: logger,
        );

        expect(await installer.ensureInstalled(), const BundledInstalled());
        expect(
          await installer.ensureInstalled(),
          const BundledAlreadyInstalled(),
        );
        expect(channel.copyCalls, 1);

        channel.version = 'hash-b';
        expect(await installer.ensureInstalled(), const BundledInstalled());
        expect(channel.copyCalls, 2);

        channel.version = null;
        expect(
          await installer.ensureInstalled(),
          const BundledInstallFailed(ModelFailure()),
        );

        channel
          ..version = 'hash-c'
          ..shouldFailCopy = true;
        expect(
          await installer.ensureInstalled(),
          const BundledInstallFailed(StorageFailure()),
        );
        expect(logger.count, 1);
      },
    );
  }
}
