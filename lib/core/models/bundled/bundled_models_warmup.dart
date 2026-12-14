import '../../../features/voice_assistant/data/local_speech_transcriber.dart';
import '../../errors/handlers/error_logger.dart';
import 'bundled_asset_installer.dart';
import 'bundled_install_result.dart';

/// Runs bundled voice install then starts ASR warmup without blocking startup
Future<void> warmVoiceModels({
  required BundledAssetInstaller installer,
  required LocalSpeechTranscriber? transcriber,
  required ErrorLogger logger,
}) async {
  final result = await installer.ensureInstalled();
  if (result is BundledInstallFailed) {
    logger.log(
      result.failure,
      StackTrace.current,
      context: installer.spec.logContext,
    );
  }
  if (transcriber != null) await transcriber.warmup();
}

/// Runs bundled vision model install in the background and logs failures
Future<void> warmVisionModels({
  required BundledAssetInstaller installer,
  required ErrorLogger logger,
}) async {
  final result = await installer.ensureInstalled();
  if (result is BundledInstallFailed) {
    logger.log(
      result.failure,
      StackTrace.current,
      context: installer.spec.logContext,
    );
  }
}
