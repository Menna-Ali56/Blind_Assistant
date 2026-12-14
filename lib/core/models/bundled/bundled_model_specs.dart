import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../../features/dev_tools/voice_lab/voice_lab_constants.dart';
import '../../../features/object_detection/data/detector_settings.dart';
import '../../../features/text_to_speech/data/sherpa_tts_paths.dart';
import '../../../features/text_to_speech/data/sherpa_tts_settings.dart';
import 'bundled_asset_channel.dart';
import 'bundled_asset_spec.dart';

Future<Directory> externalModelRoot() async =>
    await getExternalStorageDirectory() ??
    await getApplicationDocumentsDirectory();

/// Shared bundled asset specs for Piper voice and vision models
abstract final class BundledModelSpecs {
  static const BundledAssetSpec piper = BundledAssetSpec(
    assetFolder: BundledAssetSettings.piperAssetFolder,
    targetSubfolder: SherpaTtsSettings.modelFolder,
    requiredFile: SherpaTtsSettings.modelFile,
    targetRoot: defaultTtsFolder,
    logContext: BundledAssetSettings.piperLogContext,
  );

  static const BundledAssetSpec voice = BundledAssetSpec(
    assetFolder: BundledAssetSettings.voiceAssetFolder,
    targetSubfolder: VoiceLabModelFiles.modelsFolder,
    requiredFile: VoiceLabModelFiles.asrModel,
    targetRoot: externalModelRoot,
    logContext: BundledAssetSettings.voiceLogContext,
  );

  static const BundledAssetSpec vision = BundledAssetSpec(
    assetFolder: BundledAssetSettings.visionAssetFolder,
    targetSubfolder: DetectorSettings.modelsFolder,
    requiredFile: DetectorSettings.modelFile,
    targetRoot: externalModelRoot,
    logContext: BundledAssetSettings.visionLogContext,
  );
}
