import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/features/text_to_speech/text_to_speech.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sherpa_tts_fakes.dart';

void main() {
  test(
    'retries piper once after install finishes following missing files',
    () async {
      var hasFiles = false;
      final fallback = FakeFallbackChannel();
      final player = FakeWaveAudioPlayer();
      final channel = SherpaSpeechChannel(
        sherpa: SherpaTtsDataSource(
          locatePaths: () async => hasFiles ? fakePaths : null,
          startWorker: (_) async => FakeTtsSynthesizer(),
        ),
        player: player,
        fallback: fallback,
        logger: RecordingLogger(),
      );

      await channel.speak(
        'جملة اولى',
        languageCode: AppLanguages.arabic,
        priority: OutputPriority.normal,
      );
      expect(channel.isUsingFallback, isTrue);
      expect(fallback.spoken, hasLength(1));

      hasFiles = true;
      channel.notifyModelInstalled();
      await channel.speak(
        'جملة ثانية',
        languageCode: AppLanguages.arabic,
        priority: OutputPriority.normal,
      );
      expect(channel.isUsingFallback, isFalse);
      expect(player.played, hasLength(1));
    },
  );

  test('does not retry a second time if files are still missing', () async {
    final fallback = FakeFallbackChannel();
    final channel = SherpaSpeechChannel(
      sherpa: SherpaTtsDataSource(
        locatePaths: () async => null,
        startWorker: (_) async => FakeTtsSynthesizer(),
      ),
      player: FakeWaveAudioPlayer(),
      fallback: fallback,
      logger: RecordingLogger(),
    );

    await channel.speak(
      'اولى',
      languageCode: AppLanguages.arabic,
      priority: OutputPriority.normal,
    );
    channel.notifyModelInstalled();
    await channel.speak(
      'ثانية',
      languageCode: AppLanguages.arabic,
      priority: OutputPriority.normal,
    );
    expect(channel.isUsingFallback, isTrue);

    channel.notifyModelInstalled();
    expect(channel.isUsingFallback, isTrue);
  });
}
