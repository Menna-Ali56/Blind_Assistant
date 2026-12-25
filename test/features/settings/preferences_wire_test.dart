import 'package:baseer/features/settings/data/remote/preferences_wire.dart';
import 'package:baseer/features/settings/domain/entities/app_settings.dart';
import 'package:baseer/features/settings/domain/speech_rates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every voice rate fits the backend range', () {
    for (final rate in VoiceRate.values) {
      final value = SpeechRates.of(rate);

      expect(value, inInclusiveRange(0.5, 3.0));
    }
  });

  test('settings become the backend field names', () {
    final body = PreferencesWire.body(
      const AppSettings(voiceRate: VoiceRate.fast, wakeWord: false),
    );

    expect(body[PreferencesWire.speechRate], SpeechRates.of(VoiceRate.fast));
    expect(body[PreferencesWire.wakeWord], isFalse);
    expect(body[PreferencesWire.haptics], isTrue);
    expect(body[PreferencesWire.highContrast], isFalse);
  });
}
