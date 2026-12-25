import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/features/text_to_speech/text_to_speech.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sherpa_tts_fakes.dart';

void main() {
  test('falls back to platform tts and logs when model is missing', () async {
    final fallback = FakeFallbackChannel();
    final player = FakeWaveAudioPlayer();
    final logger = RecordingLogger();
    final channel = SherpaSpeechChannel(
      sherpa: SherpaTtsDataSource(
        locatePaths: () async => null,
        startWorker: (_) async => FakeTtsSynthesizer(),
      ),
      player: player,
      fallback: fallback,
      logger: logger,
    );

    await channel.speak(
      'مرحبا',
      languageCode: AppLanguages.arabic,
      priority: OutputPriority.normal,
    );

    expect(channel.isUsingFallback, isTrue);
    expect(player.played, isEmpty);
    expect(fallback.spoken, [('مرحبا', AppLanguages.arabic)]);
    expect(logger.errors, hasLength(2));
  });

  test('falls back permanently and logs when worker init fails', () async {
    var attempts = 0;
    final fallback = FakeFallbackChannel();
    final logger = RecordingLogger();
    final channel = SherpaSpeechChannel(
      sherpa: SherpaTtsDataSource(
        locatePaths: () async => fakePaths,
        startWorker: (_) async {
          attempts++;
          throw StateError('init failed');
        },
      ),
      player: FakeWaveAudioPlayer(),
      fallback: fallback,
      logger: logger,
    );

    await channel.speak(
      'جملة اولى',
      languageCode: AppLanguages.arabic,
      priority: OutputPriority.normal,
    );
    await channel.speak(
      'جملة تانية',
      languageCode: AppLanguages.arabic,
      priority: OutputPriority.normal,
    );

    // tried twice for the first sentence and never again
    expect(attempts, 2);
    expect(channel.isUsingFallback, isTrue);
    expect(fallback.spoken, hasLength(2));
    expect(logger.errors, hasLength(2));
  });

  test('falls back and logs when synthesis returns empty audio', () async {
    final fallback = FakeFallbackChannel();
    final logger = RecordingLogger();
    final channel = SherpaSpeechChannel(
      sherpa: SherpaTtsDataSource(
        locatePaths: () async => fakePaths,
        startWorker: (_) async => FakeTtsSynthesizer(
          onSynthesize: (_, _) async => SherpaSynthesizedAudio.empty,
        ),
      ),
      player: FakeWaveAudioPlayer(),
      fallback: fallback,
      logger: logger,
    );

    await channel.speak(
      'اختبار',
      languageCode: AppLanguages.arabic,
      priority: OutputPriority.normal,
    );

    expect(fallback.spoken, [('اختبار', AppLanguages.arabic)]);
    expect(logger.errors, hasLength(2));
  });
}
