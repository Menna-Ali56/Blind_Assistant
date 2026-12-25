import 'package:flutter/services.dart';

/// Channel names and common keys for bundled Android asset installation
abstract final class BundledAssetSettings {
  static const String channelName = 'com.example.blind_app/asset_copy';
  static const String copyMethod = 'copyAssetFolder';
  static const String readTextMethod = 'readAssetText';
  static const String assetPathArg = 'assetPath';
  static const String targetPathArg = 'targetPath';

  static const String versionFile = 'version.txt';
  static const String tempSuffix = '.tmp';
  static const String backupSuffix = '.old';
  static const String notFoundErrorCode = 'asset_not_found';

  static const String piperAssetFolder = 'piper';
  static const String voiceAssetFolder = 'voice_models';
  static const String visionAssetFolder = 'vision_models';
  static const String currencyAssetFolder = 'currency_models';
  static const String ocrAssetFolder = 'ocr_models';

  static const String piperLogContext = 'piper_installer';
  static const String voiceLogContext = 'voice_installer';
  static const String visionLogContext = 'vision_installer';
  static const String currencyLogContext = 'currency_installer';
  static const String ocrLogContext = 'ocr_installer';
}

abstract interface class BundledAssetChannel {
  Future<String?> readText(String assetPath);

  Future<void> copyFolder({
    required String assetPath,
    required String targetPath,
  });
}

class MethodChannelBundledAssetChannel implements BundledAssetChannel {
  const MethodChannelBundledAssetChannel({
    this.channel = const MethodChannel(BundledAssetSettings.channelName),
  });

  final MethodChannel channel;

  @override
  Future<String?> readText(String assetPath) => channel.invokeMethod<String>(
    BundledAssetSettings.readTextMethod,
    {BundledAssetSettings.assetPathArg: assetPath},
  );

  @override
  Future<void> copyFolder({
    required String assetPath,
    required String targetPath,
  }) => channel.invokeMethod<void>(BundledAssetSettings.copyMethod, {
    BundledAssetSettings.assetPathArg: assetPath,
    BundledAssetSettings.targetPathArg: targetPath,
  });
}
