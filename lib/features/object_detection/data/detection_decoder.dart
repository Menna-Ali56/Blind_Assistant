import 'dart:math' as math;

import '../domain/entities/detected_object.dart';
import 'detector_settings.dart';

/// Turns logits and center boxes into objects above the score limit
List<DetectedObject> decodeDetections({
  required List<double> logits,
  required List<double> boxes,
  int classes = DetectorSettings.classCount,
  double minScore = DetectorSettings.minScore,
}) {
  const step = DetectorSettings.boxValues;
  final queries = math.min(boxes.length ~/ step, logits.length ~/ classes);
  final found = <DetectedObject>[];
  for (var query = 0; query < queries; query++) {
    var best = 0;
    var top = double.negativeInfinity;
    for (var label = 0; label < classes; label++) {
      final value = logits[query * classes + label];
      if (value > top) {
        top = value;
        best = label;
      }
    }
    final score = _sigmoid(top);
    if (score < minScore) continue;
    final at = query * step;
    final halfWidth = boxes[at + 2] / 2;
    final halfHeight = boxes[at + 3] / 2;
    found.add(
      DetectedObject(
        labelId: best,
        score: score,
        left: _unit(boxes[at] - halfWidth),
        top: _unit(boxes[at + 1] - halfHeight),
        right: _unit(boxes[at] + halfWidth),
        bottom: _unit(boxes[at + 1] + halfHeight),
      ),
    );
  }
  return found;
}

double _sigmoid(double value) {
  const limit = DetectorSettings.logitLimit;
  return 1 / (1 + math.exp(-value.clamp(-limit, limit)));
}

double _unit(double value) => value.clamp(0.0, 1.0).toDouble();
