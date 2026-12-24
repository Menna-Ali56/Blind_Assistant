import 'dart:async';

import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/features/text_to_speech/text_to_speech.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sherpa_tts_fakes.dart';

void main() {
  late FakeFallbackChannel phoneVoice;
  late FakeWaveAudioPlayer player;
  late RecordingLogger logger;

  setUp(() {
    phoneVoice = FakeFallbackChannel();
    player = FakeWaveAudioPlayer();
    logger = RecordingLogger();
  });

  SherpaSpeechChannel channelOf(SherpaTtsDataSource kareem) =>
      SherpaSpeechChannel(
        sherpa: kareem,
        player: player,
        fallback: phoneVoice,
        logger: logger,
      );

  Future<void> say(
    SherpaSpeechChannel channel,
    String text, {
    String languageCode = AppLanguages.arabic,
  }) => channel.speak(
    text,
    languageCode: languageCode,
    priority: OutputPriority.normal,
  );

  test('the first sentence waits for Kareem to be copied and loaded', () async {
    final installed = Completer<void>();
    final channel = channelOf(
      SherpaTtsDataSource(
        locatePaths: () async {
          await installed.future;
          return fakePaths;
        },
        startWorker: (_) async => FakeTtsSynthesizer(),
      ),
    );

    final spoken = say(channel, 'جملة');
    await pumpEventQueue();
    expect(player.played, isEmpty);
    expect(phoneVoice.spoken, isEmpty);

    installed.complete();
    await spoken;
    expect(player.played, hasLength(1));
    expect(phoneVoice.spoken, isEmpty);
  });

  test('one bad sentence is made again by Kareem himself', () async {
    var calls = 0;
    var loads = 0;
    final channel = channelOf(
      SherpaTtsDataSource(
        locatePaths: () async => fakePaths,
        startWorker: (_) async {
          loads++;
          return FakeTtsSynthesizer(
            onSynthesize: (_, _) async =>
                ++calls == 1 ? throw StateError('bad') : fakeAudio,
          );
        },
      ),
    );

    await say(channel, 'جملة');
    expect(player.played, hasLength(1));
    expect(loads, 2);
    expect(phoneVoice.spoken, isEmpty);
    expect(logger.errors, hasLength(1));
  });

  test('a loading that never ends gives up and is written once', () async {
    final channel = channelOf(
      SherpaTtsDataSource(
        locatePaths: () => Completer<SherpaTtsPaths?>().future,
        loadLimit: const Duration(milliseconds: 5),
      ),
    );
    await say(channel, 'اولى');
    await say(channel, 'ثانية');
    expect(channel.isUsingFallback, isTrue);
    expect(phoneVoice.spoken.map((item) => item.$1), ['اولى', 'ثانية']);
    expect(
      logger.errors.whereType<SpeechException>().where(
        (error) => error.code == SherpaTtsSettings.gaveUpCode,
      ),
      hasLength(1),
    );
  });

  test('English stays with the voice of the phone', () async {
    final kareem = FakeTtsSynthesizer();
    final channel = channelOf(
      SherpaTtsDataSource(
        locatePaths: () async => fakePaths,
        startWorker: (_) async => kareem,
      ),
    );
    await say(channel, 'hello', languageCode: AppLanguages.english);
    expect(phoneVoice.spoken, [('hello', AppLanguages.english)]);
    expect(kareem.calls, isEmpty);
  });
}
