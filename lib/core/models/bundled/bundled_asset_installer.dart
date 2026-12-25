import 'dart:io';

import '../../errors/failures/model_failure.dart';
import '../../errors/failures/storage_failure.dart';
import '../../errors/handlers/error_logger.dart';
import 'bundled_asset_channel.dart';
import 'bundled_asset_spec.dart';
import 'bundled_install_result.dart';
import 'verified_model_file.dart';

/// Installs a bundled Android asset folder atomically with version marker
class BundledAssetInstaller {
  BundledAssetInstaller({
    required this.spec,
    this.channel = const MethodChannelBundledAssetChannel(),
    this.logger = const ErrorLogger(),
    this._hasher = sha256OfFile,
  });

  final BundledAssetSpec spec;
  final BundledAssetChannel channel;
  final ErrorLogger logger;
  final FileHasher _hasher;
  Future<BundledInstallResult>? _inFlight;

  Future<BundledInstallResult> ensureInstalled() =>
      _inFlight ??= _run().whenComplete(() => _inFlight = null);

  Future<BundledInstallResult> _run() async {
    Directory? tempDir;
    try {
      final version = await _readBundledVersion();
      if (version == null) return const BundledInstallFailed(ModelFailure());
      final sep = Platform.pathSeparator;
      final root = (await spec.targetRoot()).path;
      final target = Directory('$root$sep${spec.targetSubfolder}');
      if (await _isCurrentInstall(target, version)) {
        return const BundledAlreadyInstalled();
      }
      tempDir = Directory('${target.path}${BundledAssetSettings.tempSuffix}');
      await _deleteIfExists(tempDir);
      await channel.copyFolder(
        assetPath: spec.assetFolder,
        targetPath: tempDir.path,
      );
      if (!await _isExpectedModel(tempDir)) {
        await _deleteIfExists(tempDir);
        return const BundledInstallFailed(ModelFailure());
      }
      await _writeMarker(tempDir, version);
      await _swapIntoPlace(tempDir, target);
      return const BundledInstalled();
    } catch (error, stackTrace) {
      await _deleteIfExists(tempDir);
      logger.log(error, stackTrace, context: spec.logContext);
      return const BundledInstallFailed(StorageFailure());
    }
  }

  /// A damaged or replaced model must never reach the loader
  Future<bool> _isExpectedModel(Directory dir) async {
    final expected = spec.expectedHash;
    if (expected == null) return true;
    final path = '${dir.path}${Platform.pathSeparator}${spec.requiredFile}';
    return await _hasher(path) == expected;
  }

  Future<String?> _readBundledVersion() async {
    final raw = await channel.readText(
      '${spec.assetFolder}/${spec.markerFile}',
    );
    final trimmed = raw?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  Future<bool> _isCurrentInstall(Directory target, String expected) async {
    final sep = Platform.pathSeparator;
    final marker = File('${target.path}$sep${spec.markerFile}');
    final requiredFile = File('${target.path}$sep${spec.requiredFile}');
    if (!await marker.exists() || !await requiredFile.exists()) return false;
    return (await marker.readAsString()).trim() == expected;
  }

  Future<void> _writeMarker(Directory dir, String version) async {
    final marker = File(
      '${dir.path}${Platform.pathSeparator}${spec.markerFile}',
    );
    await marker.writeAsString(version, flush: true);
  }

  Future<void> _swapIntoPlace(Directory tempDir, Directory target) async {
    await target.parent.create(recursive: true);
    final backup = Directory(
      '${target.path}${BundledAssetSettings.backupSuffix}',
    );
    await _deleteIfExists(backup);
    if (await target.exists()) await target.rename(backup.path);
    await tempDir.rename(target.path);
    await _deleteIfExists(backup);
  }

  Future<void> _deleteIfExists(Directory? dir) async {
    if (dir != null && await dir.exists()) await dir.delete(recursive: true);
  }
}
