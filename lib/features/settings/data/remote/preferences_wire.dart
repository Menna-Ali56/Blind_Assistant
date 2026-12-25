import '../../domain/entities/app_settings.dart';
import '../../domain/speech_rates.dart';

abstract final class PreferencesWire {
  static const String speechRate = 'speechRate';
  static const String highContrast = 'highContrastEnabled';
  static const String haptics = 'hapticEnabled';
  static const String wakeWord = 'voiceWakeWordEnabled';

  static Map<String, Object?> body(AppSettings settings) => {
    speechRate: SpeechRates.of(settings.voiceRate),
    highContrast: settings.highContrast,
    haptics: settings.haptics,
    wakeWord: settings.wakeWord,
  };
}
