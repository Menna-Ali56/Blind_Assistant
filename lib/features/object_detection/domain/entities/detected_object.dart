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

  @override
  List<Object?> get props => [labelId, score, left, top, right, bottom];
}
