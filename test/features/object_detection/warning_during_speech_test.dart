import 'package:baseer/core/output/output.dart';
import 'package:baseer/features/object_detection/object_detection.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/output/timed_output_fakes.dart';
import 'control_test_support.dart';

DetectedObject _person({required double height}) => DetectedObject(
  labelId: 0,
  score: 0.9,
  left: 0.4,
  top: 0,
  right: 0.6,
  bottom: height,
);

void main() {
  testWidgets('a person close ahead is told in the middle of long speech', (
    tester,
  ) async {
    final channel = TimedChannel(() => tester.binding.clock.now());
    final output = OutputCoordinator(channel);
    addTearDown(output.dispose);
    final harness = ControlHarness(
      obstacles: true,
      output: output,
      pause: const Duration(milliseconds: 100),
    );
    harness.detector.found = [_person(height: 0.1)];
    output.submit(
      const OutputMessage(
        text: 'a long page',
        languageCode: 'en',
        priority: OutputPriority.reply,
      ),
    );
    harness.cubit.start().ignore();
    await tester.pump(const Duration(milliseconds: 500));
    expect(channel.texts, ['a long page']);

    final before = harness.detector.detects;
    await tester.pump(const Duration(seconds: 1));
    expect(harness.detector.detects, greaterThan(before));

    harness.detector.found = [_person(height: 0.9)];
    final seen = tester.binding.clock.now();
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(channel.texts, ['a long page', 'Stop, person close ahead']);
    expect(
      channel.startOf('Stop, person close ahead').difference(seen),
      lessThan(const Duration(milliseconds: 250)),
    );

    harness.cubit.stop();
    await tester.pump(const Duration(seconds: 1));
    await harness.cubit.close();
    await tester.pump(const Duration(seconds: 20));
  });
}
