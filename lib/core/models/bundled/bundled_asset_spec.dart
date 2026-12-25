import 'dart:io';

import 'bundled_asset_channel.dart';

typedef TargetRootLookup = Future<Directory> Function();

/// Configuration describing one bundled Android asset folder to install
class BundledAssetSpec {
  const BundledAssetSpec({
    required this.assetFolder,
    required this.targetSubfolder,
    required this.requiredFile,
    required this.targetRoot,
    required this.logContext,
    this.markerFile = BundledAssetSettings.versionFile,
    this.expectedHash,
  });

  final String assetFolder;
  final String targetSubfolder;
  final String requiredFile;
  final TargetRootLookup targetRoot;
  final String logContext;
  final String markerFile;

  /// Sha256 of [requiredFile] checked once after the copy, null skips it
  final String? expectedHash;

  BundledAssetSpec withRoot(TargetRootLookup root) => BundledAssetSpec(
    assetFolder: assetFolder,
    targetSubfolder: targetSubfolder,
    requiredFile: requiredFile,
    targetRoot: root,
    logContext: logContext,
    markerFile: markerFile,
    expectedHash: expectedHash,
  );
}
