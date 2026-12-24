import 'dart:async';

import 'package:baseer/features/object_detection/domain/entities/detection_purpose.dart';
import 'package:baseer/features/object_detection/object_detection.dart';
import 'package:flutter_test/flutter_test.dart';

import 'control_test_support.dart';

void main() {
  late ControlHarness harness;

  setUp(() {
    harness = ControlHarness(obstacles: true);
    harness.spy!.words = Completer<void>();
    addTearDown(harness.cubit.close);
  });

  test('obstacle mode starts only after its words are ready', () async {
    harness.cubit.purpose = DetectionPurpose.obstacles;
    unawaited(harness.cubit.start());
    await pumpEventQueue();
    expect(harness.cubit.status, DetectionStatus.starting);
    expect(harness.spy!.frames, isEmpty);

    harness.spy!.words!.complete();
    await pumpEventQueue(times: 1);
    await Future<void>.delayed(Duration.zero);
    expect(harness.cubit.status, DetectionStatus.running);
  });

  test('the objects screen does not wait for the warning words', () async {
    harness.detector.onDetect = (_) => harness.cubit.stop();
    await harness.cubit.start();
    expect(harness.detector.detects, 1);
  });

  test('the objects screen says it is looking before the model is ready', () {
    final loading = harness.cubit.texts.spoken(DetectionStage.loading);
    unawaited(harness.cubit.start());
    expect(harness.channel.spoken, [loading]);
    expect(harness.detector.loads, 0);
  });

  test('a missing model is told at once while words are made', () async {
    harness.cubit.purpose = DetectionPurpose.obstacles;
    harness.detector.ready = false;
    await harness.cubit.start();
    expect(harness.cubit.status, DetectionStatus.stopped);
  });
}
