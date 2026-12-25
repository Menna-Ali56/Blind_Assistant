import 'dart:async';

import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/spoken_text/spoken_text.dart';
import 'package:baseer/features/settings/domain/entities/app_settings.dart';
import 'package:baseer/features/settings/domain/speech_rates.dart';
import 'package:baseer/features/text_to_speech/text_to_speech.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sherpa_tts_fakes.dart';

void main() {
  test('synthesizes arabic with mapped speed and plays wav', () async {
    final synth = FakeTtsSynthesizer();
    final player = FakeWaveAudioPlayer();
    final fallback = FakeFallbackChannel();
    final channel = SherpaSpeechChannel(
      sherpa: SherpaTtsDataSource(
        locatePaths: () async => fakePaths,
        startWorker: (_) async => synth,
      ),
      player: player,
      fallback: fallback,
      speed: () => SpeechRates.of(VoiceRate.fast),
    );

    await channel.speak(
      'أمامك كرسي',
      languageCode: AppLanguages.arabic,
      priority: OutputPriority.high,
    );

    expect(synth.calls, [(spokenArabicOf('أمامك كرسي'), 1.5)]);
    expect(player.played, hasLength(1));
    expect(fallback.spoken, isEmpty);
  });

  test(
    'stop during synthesis skips playback and english uses fallback',
    () async {
      final gate = Completer<SherpaSynthesizedAudio>();
      final player = FakeWaveAudioPlayer();
      final fallback = FakeFallbackChannel();
      final channel = SherpaSpeechChannel(
        sherpa: SherpaTtsDataSource(
          locatePaths: () async => fakePaths,
          startWorker: (_) async =>
              FakeTtsSynthesizer(onSynthesize: (_, _) => gate.future),
        ),
        player: player,
        fallback: fallback,
      );

      final pending = channel.speak(
        'جملة طويلة',
        languageCode: AppLanguages.arabic,
        priority: OutputPriority.normal,
      );
      await channel.stop();
      gate.complete(fakeAudio);
      await pending;

      await channel.speak(
        'Hello',
        languageCode: AppLanguages.english,
        priority: OutputPriority.normal,
      );

      expect(player.played, isEmpty);
      expect(fallback.spoken, [('Hello', AppLanguages.english)]);
    },
  );
}
