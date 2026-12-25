import 'dart:async';

import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/errors/exceptions/speech_exception.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/features/text_to_speech/text_to_speech.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sherpa_tts_fakes.dart';

void main() {
  test(
    'a late sentence is made again and the phone voice stays silent',
    () async {
      var calls = 0;
      final fallback = FakeFallbackChannel();
      final player = FakeWaveAudioPlayer();
      final logger = RecordingLogger();
      final channel = SherpaSpeechChannel(
        sherpa: SherpaTtsDataSource(
          locatePaths: () async => fakePaths,
          synthesizeTimeout: const Duration(milliseconds: 20),
          startWorker: (_) async => FakeTtsSynthesizer(
            onSynthesize: (_, _) {
              calls++;
              if (calls == 1) return Completer<SherpaSynthesizedAudio>().future;
              return Future.value(fakeAudio);
            },
          ),
        ),
        player: player,
        fallback: fallback,
        logger: logger,
      );

      await channel.speak(
        'جملة اولى',
        languageCode: AppLanguages.arabic,
        priority: OutputPriority.normal,
      );
      expect(channel.isUsingFallback, isFalse);
      expect(fallback.spoken, isEmpty);
      expect(player.played, hasLength(1));
      expect(logger.errors.single, isA<SpeechException>());
      expect(
        (logger.errors.single as SpeechException).code,
        SherpaTtsSettings.synthFailedCode,
      );

      await channel.speak(
        'جملة ثانية',
        languageCode: AppLanguages.arabic,
        priority: OutputPriority.normal,
      );
      expect(channel.isUsingFallback, isFalse);
      expect(player.played, hasLength(2));
    },
  );
}
