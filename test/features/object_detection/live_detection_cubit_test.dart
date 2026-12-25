import 'package:baseer/features/object_detection/object_detection.dart';
import 'package:flutter_test/flutter_test.dart';

import 'detection_test_support.dart';

const DetectedObject chair = DetectedObject(
  labelId: 56,
  score: 0.9,
  left: 0.4,
  top: 0,
  right: 0.6,
  bottom: 1,
);

void main() {
  late DetectionHarness harness;

  setUp(() => harness = DetectionHarness());
  tearDown(() => harness.cubit.close());

  test('speaks what it finds and stops when asked', () async {
    harness.detector.found = const [chair];
    harness.stopAfter(2);

    await harness.cubit.start();
    await pumpEventQueue();

    final texts = harness.cubit.texts;
    expect(harness.cubit.state.stage, DetectionStage.stopped);
    expect(harness.session.opened, 1);
    expect(harness.session.closed, 1);
    expect(harness.detector.detects, 2);
    expect(harness.channel.spoken, contains('chair ahead'));
    expect(
      harness.channel.spoken,
      contains(texts.spoken(DetectionStage.stopped)),
    );
  });

  test('missing model is spoken and the camera loop never starts', () async {
    harness.detector.ready = false;

    await harness.cubit.start();
    await pumpEventQueue();

    expect(harness.cubit.state.stage, DetectionStage.modelMissing);
    expect(harness.detector.detects, 0);
    expect(
      harness.channel.spoken,
      contains(harness.cubit.texts.spoken(DetectionStage.modelMissing)),
    );
  });

  test('camera failure ends in failed', () async {
    harness.session.openError = StateError('no camera');

    await harness.cubit.start();

    expect(harness.cubit.state.stage, DetectionStage.failed);
    expect(harness.detector.loads, 0);
  });

  test('repeated detect errors end in failed', () async {
    harness.detector.detectError = StateError('bad frame');

    await harness.cubit.start();

    expect(harness.cubit.state.stage, DetectionStage.failed);
    expect(harness.detector.detects, DetectorSettings.maxFailures);
  });

  test('start again works after a stop and close frees the model', () async {
    harness.stopAfter(1);
    await harness.cubit.start();
    harness.stopAfter(2);
    await harness.cubit.start();
    await harness.cubit.close();

    expect(harness.detector.detects, 2);
    expect(harness.session.opened, 2);
    expect(harness.session.closed, 3);
    expect(harness.detector.closes, 1);
  });

  test('a quick stop and start keeps only one loop', () async {
    harness.stopAfter(1);
    final first = harness.cubit.start();
    await pumpEventQueue();
    harness.stopAfter(3);
    final second = harness.cubit.start();
    await Future.wait([first, second]);

    expect(harness.detector.detects, 3);
    expect(harness.session.framesTaken, 3);
  });
}
