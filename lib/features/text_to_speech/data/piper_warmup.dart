import 'package:get_it/get_it.dart';

import '../../../core/errors/exceptions/speech_exception.dart';
import 'data_sources/sherpa_tts_data_source.dart';

/// Loads Kareem when the app opens. A failure is met and logged by the first
/// sentence, which tries again
Future<void> warmPiperModel(GetIt locator) async {
  if (!locator.isRegistered<SherpaTtsDataSource>()) return;
  try {
    await locator<SherpaTtsDataSource>().initialize();
  } on SpeechException {
    return;
  }
}
