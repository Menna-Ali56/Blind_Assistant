import 'dart:math' as math;

import '../../domain/entities/detected_object.dart';
import '../detector_settings.dart';
import 'lite_anchors.dart';
import 'lite_candidates.dart';
import 'lite_labels.dart';
import 'lite_settings.dart';

final List<Anchor> _anchors = buildAnchors();

/// Turns the raw rows into boxes and keeps the best one of each object
List<DetectedObject> decodeCandidates(LiteCandidates found) {
  final order = List<int>.generate(found.rows.length, (i) => i)
    ..sort((a, b) => found.scores[b].compareTo(found.scores[a]));
  final kept = <DetectedObject>[];
  for (final i in order) {
    final label = appLabelOf(found.labels[i]);
    if (label == null) continue;
    final next = _objectAt(found, i, label);
    if (!kept.any((best) => _isSame(best, next))) kept.add(next);
  }
  return kept;
}

bool _isSame(DetectedObject a, DetectedObject b) =>
    a.labelId == b.labelId && a.overlapWith(b) > LiteSettings.sameBoxOverlap;

DetectedObject _objectAt(LiteCandidates found, int i, int label) {
  final anchor = _anchors[found.rows[i]];
  final at = i * DetectorSettings.boxValues;
  final y = found.boxes[at] * anchor.height + anchor.y;
  final x = found.boxes[at + 1] * anchor.width + anchor.x;
  final halfHeight = math.exp(found.boxes[at + 2]) * anchor.height / 2;
  final halfWidth = math.exp(found.boxes[at + 3]) * anchor.width / 2;
  return DetectedObject(
    labelId: label,
    score: found.scores[i],
    left: _part(x - halfWidth),
    top: _part(y - halfHeight),
    right: _part(x + halfWidth),
    bottom: _part(y + halfHeight),
  );
}

double _part(double pixels) =>
    (pixels / LiteSettings.inputSize).clamp(0.0, 1.0).toDouble();
