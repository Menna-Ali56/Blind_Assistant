import 'dart:async';

import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/feedback/feedback_cue.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/features/obstacle_warning/data/obstacle_settings.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/pick_warning.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/rate_obstacle.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/warning_filter.dart';
import 'package:baseer/features/obstacle_warning/obstacle_warnings.dart';
import 'package:baseer/features/obstacle_warning/presentation/obstacle_voice.dart';
import 'package:baseer/features/settings/domain/speech_rates.dart';
import 'package:baseer/features/text_to_speech/text_to_speech.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/output/timed_output_fakes.dart';
import '../obstacle_warning/obstacle_test_support.dart';
import 'sherpa_tts_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeWaveAudioPlayer player;
  late FakeFallbackChannel phone;
  late TimedCues cues;
  late OutputCoordinator output;
  late ObstacleWarnings warnings;
  late ReadyWords words;

  Future<Uint8List> clip(String file, double speed) async =>
      Uint8List.sublistView(
        await rootBundle.load(ReadyWords.pathOf(file, speed)),
      );

  Future<SherpaSpeechChannel> build(
    SherpaTtsDataSource kareem, {
    double speed = 1,
  }) async {
    player = FakeWaveAudioPlayer();
    phone = FakeFallbackChannel();
    cues = TimedCues(DateTime.now);
    words = ReadyWords();
    await words.load();
    final channel = SherpaSpeechChannel(
      sherpa: kareem,
      player: player,
      fallback: phone,
      words: words,
      speed: () => speed,
      logger: RecordingLogger(),
    );
    output = OutputCoordinator(channel, cues: cues);
    addTearDown(output.dispose);
    warnings = ObstacleWarnings(
      pick: const PickWarning(RateObstacle(ObstacleSettings.rules)),
      filter: WarningFilter(ObstacleSettings.repeat),
      voice: ObstacleVoice(
        output: output,
        languageCode: () => AppLanguages.arabic,
        preparer: channel,
      ),
      gate: FakeGate(),
    );
    return channel;
  }

  void meetDanger() =>
      warnings.onFrame([box(height: ObstacleSettings.rules.dangerSize)]);

  final stuck = Completer<SherpaTtsPaths?>();
  SherpaTtsDataSource stuckKareem() =>
      SherpaTtsDataSource(locatePaths: () => stuck.future);

  test('danger reaches the user at once while Kareem is stuck', () async {
    await build(stuckKareem());
    // a page is waiting for the voice that never comes
    output.submit(
      const OutputMessage(
        text: 'صفحة طويلة',
        languageCode: AppLanguages.arabic,
        priority: OutputPriority.reply,
      ),
    );
    await pumpEventQueue();
    expect(player.played, isEmpty);

    meetDanger();
    // the tone and the vibration do not wait for any voice
    await pumpEventQueue(times: 1);
    expect(cues.played, contains(FeedbackCue.warningEmergency));
    expect(phone.haptics, [OutputHaptic.heavy]);
    await Future<void>.delayed(OutputTiming.urgentStartTarget);
    expect(player.played, [await clip('stop', 1)]);
    expect(phone.spoken, isEmpty);
  });

  test('the short word follows the speed of the user', () async {
    for (final speed in SpeechRates.values.values) {
      await build(stuckKareem(), speed: speed);
      meetDanger();
      await Future<void>.delayed(OutputTiming.urgentStartTarget);
      expect(player.played, [await clip('stop', speed)]);
    }
  });

  test('after Kareem failed the rest comes from the phone voice', () async {
    final channel = await build(
      SherpaTtsDataSource(locatePaths: () async => null),
    );
    await channel.speak(
      'جملة',
      languageCode: AppLanguages.arabic,
      priority: OutputPriority.reply,
    );
    expect(channel.isUsingFallback, isTrue);
    meetDanger();
    await Future<void>.delayed(OutputTiming.urgentStartTarget);
    expect(player.played, hasLength(1));
    expect(phone.spoken.last.$1, 'شخص قريب أمامك');
  });

  test('a prepared danger is told whole even if Kareem then hangs', () async {
    Completer<void>? hang;
    final worker = FakeTtsSynthesizer(
      onSynthesize: (_, _) async {
        await hang?.future;
        return fakeAudio;
      },
    );
    await build(
      SherpaTtsDataSource(
        locatePaths: () async => fakePaths,
        startWorker: (_) async => worker,
      ),
    );
    await warnings.makeReady();
    hang = Completer<void>();
    final made = worker.calls.length;
    meetDanger();
    await Future<void>.delayed(OutputTiming.urgentStartTarget);
    expect(player.played, [fakeAudio.wav]);
    expect(worker.calls, hasLength(made));
  });

  test('warnings start on time even when their words are not ready', () async {
    await build(stuckKareem());
    final clock = Stopwatch()..start();
    await warnings.makeReady();
    expect(
      clock.elapsed,
      lessThan(ObstacleSettings.readyLimit + const Duration(seconds: 1)),
    );
  });

  test('every clip is there and gets shorter with the speed', () async {
    for (final file in ['stop', 'watch']) {
      final lengths = [
        for (final speed in SpeechRates.values.values)
          (await clip(file, speed)).length,
      ];
      expect(lengths, [...lengths]..sort((a, b) => b.compareTo(a)));
      expect(lengths.toSet(), hasLength(SpeechRates.values.length));
    }
  });
}
