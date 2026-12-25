import 'dart:async';

import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/safety/safety.dart';
import 'package:baseer/features/object_detection/object_detection.dart';
import 'package:baseer/features/obstacle_warning/data/obstacle_settings.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/pick_warning.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/rate_obstacle.dart';
import 'package:baseer/features/obstacle_warning/presentation/texts/obstacle_texts_lookup.dart';
import 'package:flutter_test/flutter_test.dart';

import 'control_test_support.dart';

const DetectedObject chair = DetectedObject(
  labelId: 56,
  score: 0.9,
  left: 0.4,
  top: 0,
  right: 0.6,
  bottom: 1,
);

// big, in the middle of the path and a kind of obstacle, so a danger
const DetectedObject closePerson = DetectedObject(
  labelId: 0,
  score: 0.9,
  left: 0.35,
  top: 0.05,
  right: 0.65,
  bottom: 0.95,
);

ControlHarness _harness({
  ErrorSupervisor? supervisor,
  SafetyWatchdog? watchdog,
  ActiveDetection? active,
  bool obstacles = false,
  bool gateOpen = true,
}) {
  final harness = ControlHarness(
    supervisor: supervisor,
    watchdog: watchdog,
    active: active,
    obstacles: obstacles,
    gateOpen: gateOpen,
  );
  addTearDown(harness.cubit.close);
  return harness;
}

void main() {
  test('status follows the screen from pause to stop', () async {
    final harness = _harness();
    final seen = <DetectionStatus>[harness.cubit.status];
    harness.detector.onDetect = (count) {
      seen.add(harness.cubit.status);
      harness.cubit.pause();
      seen.add(harness.cubit.status);
      harness.cubit.resume();
      seen.add(harness.cubit.status);
      harness.cubit.stop();
    };

    await harness.cubit.start();
    seen.add(harness.cubit.status);

    expect(seen, [
      DetectionStatus.starting,
      DetectionStatus.running,
      DetectionStatus.paused,
      DetectionStatus.running,
      DetectionStatus.stopped,
    ]);
  });

  test('pause holds detection and resume carries on', () async {
    final harness = _harness()..detector.found = const [chair];
    harness.detector.onDetect = (count) {
      if (count == 1) harness.cubit.pause();
    };

    final run = harness.cubit.start();
    await pumpEventQueue();
    await pumpEventQueue();

    expect(harness.cubit.state.paused, isTrue);
    expect(harness.detector.detects, 1);
    expect(harness.channel.spoken, isNot(contains('chair ahead')));

    harness.detector.onDetect = (count) =>
        count >= 3 ? harness.cubit.stop() : null;
    harness.cubit.resume();
    await run;

    expect(harness.cubit.state.paused, isFalse);
    expect(harness.detector.detects, 3);
    expect(harness.channel.spoken, contains('chair ahead'));
  });

  test('pause and resume only work in their own state', () async {
    final harness = _harness();

    harness.cubit.pause();
    harness.cubit.resume();

    expect(harness.cubit.state.paused, isFalse);
    expect(harness.cubit.state.stage, DetectionStage.idle);
  });

  test('repeat says the last sentence again even a moment later', () async {
    final harness = _harness()..detector.found = const [chair];
    harness.detector.onDetect = (count) {
      if (count == 2) harness.cubit.repeat();
      if (count == 3) harness.cubit.stop();
    };

    await harness.cubit.start();

    final said = harness.channel.spoken.where((text) => text == 'chair ahead');
    expect(said.length, greaterThanOrEqualTo(2));
  });

  test('restart brings a stopped screen back', () async {
    final harness = _harness();
    harness.detector.onDetect = (count) => harness.cubit.stop();
    await harness.cubit.start();
    expect(harness.cubit.status, DetectionStatus.stopped);

    harness.cubit.restart();
    await pumpEventQueue();

    expect(harness.detector.detects, 2);
    expect(harness.session.opened, 2);
  });

  test('restart does nothing while it is running', () async {
    final harness = _harness();
    harness.detector.onDetect = (count) {
      harness.cubit.restart();
      harness.cubit.stop();
    };

    await harness.cubit.start();

    expect(harness.session.opened, 1);
  });

  group('with the obstacle warnings', () {
    test('every result goes to them', () async {
      final harness = _harness(obstacles: true)..detector.found = const [chair];
      harness.detector.onDetect = (count) =>
          count >= 3 ? harness.cubit.stop() : null;

      await harness.cubit.start();

      expect(harness.spy!.frames, hasLength(2));
      expect(harness.spy!.frames.first, const [chair]);
    });

    test('a close obstacle in the path is warned out loud', () async {
      final harness = _harness(obstacles: true)
        ..detector.found = const [closePerson];
      harness.detector.onDetect = (count) =>
          count >= 2 ? harness.cubit.stop() : null;
      final warning = const PickWarning(RateObstacle(ObstacleSettings.rules))(
        const [closePerson],
      )!;

      await harness.cubit.start();
      await pumpEventQueue();

      expect(
        harness.channel.spoken,
        contains(obstacleTextsFor('en').sentence(warning)),
      );
    });

    test('a closed mobility gate keeps the warnings silent', () async {
      final harness = _harness(obstacles: true, gateOpen: false)
        ..detector.found = const [closePerson];
      harness.detector.onDetect = (count) =>
          count >= 2 ? harness.cubit.stop() : null;
      final warning = const PickWarning(RateObstacle(ObstacleSettings.rules))(
        const [closePerson],
      )!;

      await harness.cubit.start();
      await pumpEventQueue();

      expect(
        harness.channel.spoken,
        isNot(contains(obstacleTextsFor('en').sentence(warning))),
      );
    });

    test('pause and stop silence them', () async {
      final harness = _harness(obstacles: true);
      var before = 0;
      harness.detector.onDetect = (count) {
        before = harness.spy!.stops;
        harness.cubit.pause();
      };

      final run = harness.cubit.start();
      await pumpEventQueue();
      expect(harness.spy!.stops, before + 1);

      harness.detector.onDetect = (count) => harness.cubit.stop();
      harness.cubit.resume();
      await run;

      expect(harness.spy!.stops, before + 2);
    });

    test('no frame goes to them while paused', () async {
      final harness = _harness(obstacles: true);
      harness.detector.onDetect = (count) => harness.cubit.pause();

      final run = harness.cubit.start();
      await pumpEventQueue();
      await pumpEventQueue();
      expect(harness.spy!.frames, isEmpty);

      harness.detector.onDetect = (count) => harness.cubit.stop();
      harness.cubit.resume();
      await run;
    });
  });

  group('with the watchdog', () {
    late ErrorSupervisor supervisor;
    late DateTime clock;
    late SafetyWatchdog watchdog;
    late List<ErrorReport> reports;

    setUp(() {
      supervisor = ErrorSupervisor();
      clock = DateTime(2026);
      watchdog = SafetyWatchdog(supervisor: supervisor, now: () => clock);
      reports = [];
      final subscription = supervisor.reports.listen(reports.add);
      addTearDown(() async {
        await subscription.cancel();
        await watchdog.stop();
        await supervisor.dispose();
      });
    });

    void pass(Duration time) => clock = clock.add(time);

    test('a hung detection is reported and the screen stops', () async {
      final harness = _harness(supervisor: supervisor, watchdog: watchdog);
      harness.detector.hang = Completer<void>();

      final run = harness.cubit.start();
      await pumpEventQueue();
      expect(harness.cubit.state.stage, DetectionStage.running);
      expect(watchdog.activeCount, 1);

      pass(DetectorSettings.stallTimeout + const Duration(seconds: 1));
      watchdog.check();
      expect(harness.cubit.state.stage, DetectionStage.running);

      pass(DetectorSettings.firstResultTimeout);
      watchdog.check();
      await pumpEventQueue();

      expect(harness.cubit.state.stage, DetectionStage.failed);
      expect(reports.single.failure, isA<StallFailure>());
      expect(reports.single.source, DetectorSettings.reportSource);
      expect(watchdog.activeCount, 0);
      expect(
        harness.channel.spoken,
        contains(harness.cubit.texts.spoken(DetectionStage.failed)),
      );

      harness.detector.hang!.complete();
      await run;
    });

    test('a loop that keeps finishing never stalls', () async {
      final harness = _harness(supervisor: supervisor, watchdog: watchdog);
      harness.detector.onDetect = (count) {
        pass(const Duration(seconds: 4));
        watchdog.check();
        if (count >= 4) harness.cubit.stop();
      };

      await harness.cubit.start();
      await pumpEventQueue();

      expect(reports, isEmpty);
      expect(harness.cubit.state.stage, DetectionStage.stopped);
    });

    test('a paused screen is not a stall', () async {
      final harness = _harness(supervisor: supervisor, watchdog: watchdog);
      harness.detector.onDetect = (count) => harness.cubit.pause();

      final run = harness.cubit.start();
      await pumpEventQueue();

      pass(const Duration(minutes: 5));
      watchdog.check();
      await pumpEventQueue();
      expect(reports, isEmpty);
      expect(harness.cubit.state.stage, DetectionStage.running);

      harness.detector.onDetect = (count) => harness.cubit.stop();
      harness.cubit.resume();
      await run;
    });

    test('stopping releases the watch', () async {
      final harness = _harness(supervisor: supervisor, watchdog: watchdog);
      harness.detector.onDetect = (count) => harness.cubit.stop();

      await harness.cubit.start();

      expect(watchdog.activeCount, 0);
    });

    test('a missing model is never watched', () async {
      final harness = _harness(supervisor: supervisor, watchdog: watchdog);
      harness.detector.ready = false;

      await harness.cubit.start();

      expect(watchdog.activeCount, 0);
    });
  });

  group('with the voice assistant hook', () {
    test('the screen is found while it lives and gone after close', () async {
      final active = ActiveDetection();
      final harness = _harness(active: active);
      expect(active.status, DetectionStatus.unavailable);

      DetectionStatus? inside;
      harness.detector.onDetect = (count) {
        inside = active.status;
        active.pause();
        active.repeat();
        active.resume();
        active.stop();
      };
      await harness.cubit.start();
      await harness.cubit.close();

      expect(inside, DetectionStatus.running);
      expect(active.status, DetectionStatus.unavailable);
    });

    test('a later screen is not detached by an older one', () {
      final active = ActiveDetection();
      final first = _harness(active: active);
      final second = _harness(active: active);

      active.attach(first.cubit);
      active.attach(second.cubit);
      active.detach(first.cubit);

      expect(active.status, DetectionStatus.starting);
    });
  });
}
