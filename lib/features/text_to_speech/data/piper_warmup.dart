import 'package:get_it/get_it.dart';

import '../../../core/errors/handlers/error_logger.dart';
import '../../../core/output/output_channel.dart';
import '../contracts/piper_model_installer.dart';
import 'channels/sherpa_speech_channel.dart';
import 'data_sources/sherpa_tts_data_source.dart';
import 'piper_asset_settings.dart';

/// Installs bundled Piper model if needed then prewarms the synthesizer
Future<void> warmPiperModel(GetIt locator) async {
  if (locator.isRegistered<PiperModelInstaller>()) {
    final result = await locator<PiperModelInstaller>().ensureInstalled();
    if (result is PiperInstallFailed) {
      final logger = locator.isRegistered<ErrorLogger>()
          ? locator<ErrorLogger>()
          : const ErrorLogger();
      logger.log(
        result.failure,
        StackTrace.current,
        context: PiperAssetSettings.logContext,
      );
      return;
    }
    if (locator.isRegistered<SpeechChannel>()) {
      final channel = locator<SpeechChannel>();
      if (channel is SherpaSpeechChannel) channel.notifyModelInstalled();
    }
  }
  if (locator.isRegistered<SherpaTtsDataSource>()) {
    await locator<SherpaTtsDataSource>().initialize().then<void>(
      (_) {},
      onError: (Object _) {},
    );
  }
}
