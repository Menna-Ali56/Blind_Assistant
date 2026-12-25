import 'dart:typed_data';

import 'package:baseer/features/object_detection/data/fallback_detector.dart';
import 'package:baseer/features/object_detection/data/litert/lite_settings.dart';
import 'package:baseer/features/object_detection/data/obstacle_detector.dart';
import 'package:baseer/features/object_detection/domain/entities/detection_purpose.dart';
import 'package:flutter_test/flutter_test.dart';

import 'control_test_support.dart';
import 'detection_test_support.dart';

class BrokenDetector extends FakeDetector {
  @override
  Future<bool> load() async => throw const FormatException('broken');
}

void main() {
  test('warnings use the small model and the other screen does not', () async {
    for (final purpose in DetectionPurpose.values) {
      final small = FakeDetector();
      final harness = ControlHarness(obstacleDetector: small);
      harness.cubit.purpose = purpose;
      void stop(int _) => harness.cubit.stop();
      small.onDetect = stop;
      harness.detector.onDetect = stop;
      await harness.cubit.start();
      await harness.cubit.close();
      final warns = purpose == DetectionPurpose.obstacles;
      expect(
        [small.loads, small.detects, small.closes],
        [for (var i = 0; i < 3; i++) warns ? 1 : 0],
      );
      expect(harness.detector.detects, warns ? 0 : 1);
    }
  });

  test('the bigger model answers when the small one cannot load', () async {
    for (final small in [FakeDetector()..ready = false, BrokenDetector()]) {
      final big = FakeDetector();
      final both = FallbackDetector(first: small, second: big);
      expect(await both.load(), isTrue);
      await both.detect(Uint8List(0));
      await both.close();
      expect(small.detects, 0);
      expect([big.loads, big.detects, big.closes], [1, 1, 1]);
    }
  });

  test('the small model answers alone when it loads', () async {
    final small = FakeDetector();
    final big = FakeDetector();
    final both = FallbackDetector(first: small, second: big);
    expect(await both.load(), isTrue);
    expect(big.loads, 0);
    expect(both.limits, same(small.limits));
  });

  test('a setting brings the bigger model back', () {
    final big = FakeDetector();
    expect(LiteSettings.obstacleModel, ObstacleModel.efficientDet);
    expect(obstacleDetector(objects: big), isA<FallbackDetector>());
    expect(
      obstacleDetector(objects: big, model: ObstacleModel.dfine),
      same(big),
    );
  });
}
