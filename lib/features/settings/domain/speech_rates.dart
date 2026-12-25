import 'entities/app_settings.dart';

/// The one speed table for both voices and the server, 1 is normal speed
abstract final class SpeechRates {
  static const Map<VoiceRate, double> values = {
    VoiceRate.slow: 0.75,
    VoiceRate.normal: 1.0,
    VoiceRate.fast: 1.5,
  };

  static double of(VoiceRate rate) => values[rate]!;
}
