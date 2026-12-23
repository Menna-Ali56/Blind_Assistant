import 'dart:math' as math;

import 'lite_settings.dart';

/// Center and size of one start box in input pixels
typedef Anchor = ({double x, double y, double width, double height});

/// Every start box of the model in the order of its output rows
List<Anchor> buildAnchors({int size = LiteSettings.inputSize}) => [
  for (final stride in LiteSettings.strides) ..._levelAnchors(size, stride),
];

Iterable<Anchor> _levelAnchors(int size, int stride) sync* {
  final cells = (size / stride).ceil();
  final shapes = _shapes(stride);
  for (var row = 0; row < cells; row++) {
    for (var column = 0; column < cells; column++) {
      for (final (width, height) in shapes) {
        yield (
          x: (column + 0.5) * stride,
          y: (row + 0.5) * stride,
          width: width,
          height: height,
        );
      }
    }
  }
}

List<(double, double)> _shapes(int stride) => [
  for (var step = 0; step < LiteSettings.scalesPerOctave; step++)
    for (final ratio in LiteSettings.ratios)
      _shape(
        LiteSettings.anchorScale *
            stride *
            math.pow(2, step / LiteSettings.scalesPerOctave),
        ratio,
      ),
];

(double, double) _shape(double base, double ratio) =>
    (base * math.sqrt(ratio), base / math.sqrt(ratio));
