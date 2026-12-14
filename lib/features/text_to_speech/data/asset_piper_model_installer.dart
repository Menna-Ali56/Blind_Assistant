import '../../../core/errors/handlers/error_logger.dart';
import '../../../core/models/bundled/bundled_asset_channel.dart';
import '../../../core/models/bundled/bundled_asset_installer.dart';
import '../../../core/models/bundled/bundled_asset_spec.dart';
import '../../../core/models/bundled/bundled_install_result.dart';
import '../../../core/models/bundled/bundled_model_specs.dart';
import '../contracts/piper_model_installer.dart';
import 'sherpa_tts_paths.dart';

/// PiperModelInstaller adapter backed by the shared BundledAssetInstaller
class AssetPiperModelInstaller implements PiperModelInstaller {
  AssetPiperModelInstaller({
    BundledAssetChannel channel = const MethodChannelBundledAssetChannel(),
    TtsFolderLookup folder = defaultTtsFolder,
    ErrorLogger logger = const ErrorLogger(),
  }) : _delegate = BundledAssetInstaller(
         spec: BundledAssetSpec(
           assetFolder: BundledModelSpecs.piper.assetFolder,
           targetSubfolder: BundledModelSpecs.piper.targetSubfolder,
           requiredFile: BundledModelSpecs.piper.requiredFile,
           targetRoot: folder,
           logContext: BundledModelSpecs.piper.logContext,
           markerFile: BundledModelSpecs.piper.markerFile,
         ),
         channel: channel,
         logger: logger,
       );

  final BundledAssetInstaller _delegate;

  @override
  Future<PiperInstallResult> ensureInstalled() async =>
      switch (await _delegate.ensureInstalled()) {
        BundledInstalled() => const PiperInstalled(),
        BundledAlreadyInstalled() => const PiperAlreadyInstalled(),
        BundledInstallFailed(:final failure) => PiperInstallFailed(failure),
      };
}
