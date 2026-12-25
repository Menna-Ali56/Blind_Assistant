import 'dart:io';

import 'package:baseer/core/errors/failures/model_failure.dart';
import 'package:baseer/core/errors/failures/storage_failure.dart';
import 'package:baseer/core/models/bundled/bundled_asset_channel.dart';
import 'package:baseer/features/text_to_speech/text_to_speech.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sherpa_tts_fakes.dart';

class _FakePiperAssetChannel implements BundledAssetChannel {
  _FakePiperAssetChannel({this.version, this.shouldFailCopy = false});

  String? version;
  bool shouldFailCopy;
  int copyCalls = 0;

  @override
  Future<String?> readText(String assetPath) async => version;

  @override
  Future<void> copyFolder({
    required String assetPath,
    required String targetPath,
  }) async {
    copyCalls++;
    final dir = Directory(targetPath);
    await dir.create(recursive: true);
    if (shouldFailCopy) throw const FileSystemException('copy failed');
    await File('$targetPath/${SherpaTtsSettings.modelFile}').writeAsString('m');
    await File(
      '$targetPath/${SherpaTtsSettings.tokensFile}',
    ).writeAsString('t');
    await Directory('$targetPath/${SherpaTtsSettings.dataDirName}').create();
  }
}

Future<Directory> _tempDir() async {
  final dir = await Directory.systemTemp.createTemp('piper_install_test');
  addTearDown(() async {
    if (dir.existsSync()) await dir.delete(recursive: true);
  });
  return dir;
}

void main() {
  test('fresh install copies once then skips when already installed', () async {
    final root = await _tempDir();
    final channel = _FakePiperAssetChannel(version: 'hash-a');
    final installer = AssetPiperModelInstaller(
      hasher: (_) async => SherpaTtsSettings.modelSha256,
      channel: channel,
      folder: () async => root,
    );

    expect(await installer.ensureInstalled(), const PiperInstalled());
    expect(channel.copyCalls, 1);
    expect(await installer.ensureInstalled(), const PiperAlreadyInstalled());
    expect(channel.copyCalls, 1);
  });

  test('re-copies when bundled version changes', () async {
    final root = await _tempDir();
    final channel = _FakePiperAssetChannel(version: 'hash-a');
    final installer = AssetPiperModelInstaller(
      hasher: (_) async => SherpaTtsSettings.modelSha256,
      channel: channel,
      folder: () async => root,
    );

    expect(await installer.ensureInstalled(), const PiperInstalled());
    channel.version = 'hash-b';
    expect(await installer.ensureInstalled(), const PiperInstalled());
    expect(channel.copyCalls, 2);
  });

  test('returns failure when assets are missing or copy throws', () async {
    final root = await _tempDir();
    final missing = AssetPiperModelInstaller(
      hasher: (_) async => SherpaTtsSettings.modelSha256,
      channel: _FakePiperAssetChannel(version: null),
      folder: () async => root,
    );
    expect(
      await missing.ensureInstalled(),
      const PiperInstallFailed(ModelFailure()),
    );

    final logger = RecordingLogger();
    final failing = AssetPiperModelInstaller(
      hasher: (_) async => SherpaTtsSettings.modelSha256,
      channel: _FakePiperAssetChannel(version: 'hash-a', shouldFailCopy: true),
      folder: () async => root,
      logger: logger,
    );
    expect(
      await failing.ensureInstalled(),
      const PiperInstallFailed(StorageFailure()),
    );
    expect(logger.errors, hasLength(1));
  });
}
