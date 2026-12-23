import 'dart:typed_data';

/// Output rows of the model that passed the score limit
class LiteCandidates {
  const LiteCandidates({
    required this.rows,
    required this.labels,
    required this.scores,
    required this.boxes,
  });

  final Int32List rows;
  final Int32List labels;
  final Float32List scores;

  /// Four numbers for each row, center y then x and height then width
  final Float32List boxes;
}
