/// Channel names and folder constants for bundled Piper asset installation
abstract final class PiperAssetSettings {
  static const String channelName = 'com.example.blind_app/asset_copy';
  static const String copyMethod = 'copyAssetFolder';
  static const String readTextMethod = 'readAssetText';
  static const String assetPathArg = 'assetPath';
  static const String targetPathArg = 'targetPath';

  static const String assetFolder = 'piper';
  static const String versionFile = 'version.txt';
  static const String tempSuffix = '.tmp';
  static const String backupSuffix = '.old';
  static const String notFoundErrorCode = 'asset_not_found';
  static const String logContext = 'piper_installer';
}
