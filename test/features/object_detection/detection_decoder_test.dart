import 'package:baseer/features/object_detection/data/detection_decoder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const classes = 3;

  test('keeps the best label of each query above the limit', () {
    final found = decodeDetections(
      logits: const [-5, 4, -5, -5, -5, -5],
      boxes: const [0.5, 0.5, 0.2, 0.4, 0.1, 0.1, 0.1, 0.1],
      classes: classes,
      minScore: 0.5,
    );

    expect(found, hasLength(1));
    expect(found.single.labelId, 1);
    expect(found.single.score, greaterThan(0.98));
    expect(found.single.left, closeTo(0.4, 1e-9));
    expect(found.single.top, closeTo(0.3, 1e-9));
    expect(found.single.right, closeTo(0.6, 1e-9));
    expect(found.single.bottom, closeTo(0.7, 1e-9));
  });

  test('clips boxes to the photo edges', () {
    final found = decodeDetections(
      logits: const [9, 0, 0],
      boxes: const [0.05, 0.95, 0.4, 0.4],
      classes: classes,
      minScore: 0.5,
    );

    expect(found.single.left, 0);
    expect(found.single.bottom, 1);
  });

  test('gives nothing for empty or short outputs', () {
    expect(decodeDetections(logits: const [], boxes: const []), isEmpty);
    expect(
      decodeDetections(logits: const [9, 9], boxes: const [0.5, 0.5, 1, 1]),
      isEmpty,
    );
  });
}
