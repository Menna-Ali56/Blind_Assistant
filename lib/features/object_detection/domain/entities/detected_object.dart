import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// One box from the detector with edges from 0 to 1 of the photo size
class DetectedObject extends Equatable {
  const DetectedObject({
    required this.labelId,
    required this.score,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  final int labelId;
  final double score;
  final double left;
  final double top;
  final double right;
  final double bottom;

  double get centerX => (left + right) / 2;

  double get _area => (right - left) * (bottom - top);

  /// Shared area over the whole area of both boxes, from 0 to 1
  double overlapWith(DetectedObject other) {
    final width = math.min(right, other.right) - math.max(left, other.left);
    final height = math.min(bottom, other.bottom) - math.max(top, other.top);
    if (width <= 0 || height <= 0) return 0;
    final shared = width * height;
    return shared / (_area + other._area - shared);
  }

  @override
  List<Object?> get props => [labelId, score, left, top, right, bottom];
}
