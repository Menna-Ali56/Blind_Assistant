import '../../domain/entities/app_settings.dart';

abstract final class PreferencesWire {
  static const String speechRate = 'speechRate';
  static const String highContrast = 'highContrastEnabled';
  static const String haptics = 'hapticEnabled';
  static const String wakeWord = 'voiceWakeWordEnabled';
  static const Map<VoiceRate, double> rates = {
    VoiceRate.slow: 0.75,
    VoiceRate.normal: 1.0,
    VoiceRate.fast: 1.5,
  };

  static Map<String, Object?> body(AppSettings settings) => {
    speechRate: rates[settings.voiceRate],
    highContrast: settings.highContrast,
    haptics: settings.haptics,
    wakeWord: settings.wakeWord,
  };
}
