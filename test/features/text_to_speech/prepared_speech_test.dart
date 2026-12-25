import 'dart:async';

import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/spoken_text/spoken_text.dart';
import 'package:baseer/features/obstacle_warning/data/obstacle_settings.dart';
import 'package:baseer/features/obstacle_warning/presentation/obstacle_voice.dart';
import 'package:baseer/features/text_to_speech/text_to_speech.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/output/output_test_support.dart';
import 'sherpa_tts_fakes.dart';

void main() {
  late FakeTtsSynthesizer worker;
  late FakeWaveAudioPlayer player;
  late SherpaSpeechChannel channel;
  var speed = 1.0;
  Completer<void>? stuck;

  Future<void> speak(String text) => channel.speak(
    text,
    languageCode: AppLanguages.arabic,
    priority: OutputPriority.critical,
  );

  setUp(() {
    speed = 1.0;
    stuck = null;
    worker = FakeTtsSynthesizer(
      onSynthesize: (_, _) async {
        await stuck?.future;
        return fakeAudio;
      },
    );
    player = FakeWaveAudioPlayer();
    channel = SherpaSpeechChannel(
      sherpa: SherpaTtsDataSource(
        locatePaths: () async => fakePaths,
        startWorker: (_) async => worker,
      ),
      player: player,
      fallback: FakeFallbackChannel(),
      speed: () => speed,
    );
  });

  test('a prepared warning plays while a long sentence is made', () async {
    await channel.prepare(['قف'], languageCode: AppLanguages.arabic);
    stuck = Completer<void>();
    unawaited(speak('صفحة طويلة'));
    await pumpEventQueue();
    expect(player.played, isEmpty);

    await speak('قف');
    expect(player.played, hasLength(1));
    stuck!.complete();
  });

  test('a new speed makes the audio again', () async {
    await channel.prepare(['قف'], languageCode: AppLanguages.arabic);
    speed = 1.5;
    await speak('قف');
    expect(worker.calls, [
      (spokenArabicOf('قف'), 1.0),
      (spokenArabicOf('قف'), 1.5),
    ]);
  });

  test('walking mode prepares every urgent sentence', () async {
    final voice = ObstacleVoice(
      output: OutputCoordinator(FakeChannel()),
      languageCode: () => AppLanguages.arabic,
      preparer: channel,
    );
    await voice.prepare();
    final obstacles =
        ObstacleSettings.obstacleLabels.length *
        ObstacleSettings.preparedLevels.length;
    final count = obstacles + 1;
    expect(worker.calls, hasLength(count));
    expect(worker.calls.map((call) => call.$1).toSet(), hasLength(count));
  });

  test('detection has stopped is told while a long sentence is made', () async {
    final output = OutputCoordinator(channel);
    addTearDown(output.dispose);
    final supervisor = ErrorSupervisor();
    ErrorOutputBridge(
      supervisor: supervisor,
      coordinator: output,
      languageCode: () => AppLanguages.arabic,
    ).start();
    await ObstacleVoice(
      output: output,
      languageCode: () => AppLanguages.arabic,
      preparer: channel,
    ).prepare();
    final made = worker.calls.length;
    stuck = Completer<void>();
    unawaited(speak('صفحة طويلة'));
    await pumpEventQueue();
    expect(player.played, isEmpty);

    supervisor.reportFailure(const StallFailure());
    await Future<void>.delayed(OutputTiming.urgentStartTarget);

    expect(player.played, hasLength(1));
    expect(worker.calls, hasLength(made + 1));
    stuck!.complete();
  });
}
