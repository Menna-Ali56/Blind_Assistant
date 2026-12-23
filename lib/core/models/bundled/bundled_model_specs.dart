import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../../features/currency/local/currency_model_settings.dart';
import '../../../features/dev_tools/voice_lab/voice_lab_constants.dart';
import '../../../features/object_detection/data/detector_settings.dart';
import '../../../features/ocr/recognition/arabic/arabic_ocr_settings.dart';
import '../../../features/text_to_speech/data/sherpa_tts_paths.dart';
import '../../../features/text_to_speech/data/sherpa_tts_settings.dart';
import 'bundled_asset_channel.dart';
import 'bundled_asset_spec.dart';

/// Only Android has an external app folder, asking elsewhere throws
Future<Directory> externalModelRoot() async =>
    (Platform.isAndroid ? await getExternalStorageDirectory() : null) ??
    await getApplicationDocumentsDirectory();

/// Shared bundled asset specs for every model in the app
abstract final class BundledModelSpecs {
  static const BundledAssetSpec piper = BundledAssetSpec(
    assetFolder: BundledAssetSettings.piperAssetFolder,
    targetSubfolder: SherpaTtsSettings.modelFolder,
    requiredFile: SherpaTtsSettings.modelFile,
    targetRoot: defaultTtsFolder,
    logContext: BundledAssetSettings.piperLogContext,
    expectedHash: SherpaTtsSettings.modelSha256,
  );

  static const BundledAssetSpec voice = BundledAssetSpec(
    assetFolder: BundledAssetSettings.voiceAssetFolder,
    targetSubfolder: VoiceLabModelFiles.modelsFolder,
    requiredFile: VoiceLabModelFiles.asrModel,
    targetRoot: externalModelRoot,
    logContext: BundledAssetSettings.voiceLogContext,
    expectedHash: VoiceLabModelFiles.asrSha256,
  );

  static const BundledAssetSpec vision = BundledAssetSpec(
    assetFolder: BundledAssetSettings.visionAssetFolder,
    targetSubfolder: DetectorSettings.modelsFolder,
    requiredFile: DetectorSettings.modelFile,
    targetRoot: externalModelRoot,
    logContext: BundledAssetSettings.visionLogContext,
  );

  static const BundledAssetSpec currency = BundledAssetSpec(
    assetFolder: BundledAssetSettings.currencyAssetFolder,
    targetSubfolder: CurrencyModelSettings.modelsFolder,
    requiredFile: CurrencyModelSettings.modelFile,
    targetRoot: externalModelRoot,
    logContext: BundledAssetSettings.currencyLogContext,
  );

  static const BundledAssetSpec ocr = BundledAssetSpec(
    assetFolder: BundledAssetSettings.ocrAssetFolder,
    targetSubfolder: ArabicOcrSettings.modelsFolder,
    requiredFile: ArabicOcrSettings.modelFile,
    targetRoot: externalModelRoot,
    logContext: BundledAssetSettings.ocrLogContext,
    expectedHash: ArabicOcrSettings.modelSha256,
  );
}
