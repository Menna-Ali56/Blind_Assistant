import 'package:baseer/features/cane_disclaimer/domain/repositories/mobility_gate.dart';
import 'package:baseer/features/object_detection/domain/entities/detected_object.dart';

const int personId = 0;
const int carId = 2;
const int cupId = 41;

/// Builds a box centered at [centerX] with the given height
DetectedObject box({
  int labelId = personId,
  double score = 0.9,
  double centerX = 0.5,
  double height = 0.4,
  double width = 0.2,
}) => DetectedObject(
  labelId: labelId,
  score: score,
  left: centerX - width / 2,
  top: 0,
  right: centerX + width / 2,
  bottom: height,
);

class FakeGate implements MobilityGate {
  FakeGate({this.isOpen = true});

  @override
  bool isOpen;

  @override
  Future<bool> check() async => isOpen;
}

class FakeClock {
  DateTime value = DateTime.utc(2026, 12, 13);

  DateTime call() => value;

  void advance(Duration step) => value = value.add(step);
}
