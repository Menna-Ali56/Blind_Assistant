import 'dart:math' as math;
import 'dart:typed_data';

/// Pixel weights for one output position
class _Span {
  const _Span(this.start, this.weights);

  final int start;
  final Float64List weights;
}

/// Shrinks RGBA pixels to a square RGB picture with values from 0 to 255
///
/// Every source pixel counts, the same way the training code shrinks photos.
/// Reading only the nearest pixels gives the model a noisy picture
Float32List triangleResize(
  Uint8List rgba, {
  required int width,
  required int height,
  required int size,
}) {
  final columns = _spans(width, size);
  final rows = _spans(height, size);
  final wide = Float32List(height * size * 3);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < size; x++) {
      _mix(rgba, columns[x], y * width * 4, 4, wide, (y * size + x) * 3);
    }
  }
  final out = Float32List(size * size * 3);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      _mix(wide, rows[y], x * 3, size * 3, out, (y * size + x) * 3);
    }
  }
  return out;
}

void _mix(
  List<num> source,
  _Span span,
  int offset,
  int stride,
  Float32List target,
  int at,
) {
  var r = 0.0, g = 0.0, b = 0.0;
  var from = offset + span.start * stride;
  for (final weight in span.weights) {
    r += source[from] * weight;
    g += source[from + 1] * weight;
    b += source[from + 2] * weight;
    from += stride;
  }
  target[at] = _level(r);
  target[at + 1] = _level(g);
  target[at + 2] = _level(b);
}

double _level(double value) => (value + 0.5).floorToDouble().clamp(0, 255);

List<_Span> _spans(int source, int target) {
  final scale = source / target;
  final reach = math.max(scale, 1.0);
  return List.generate(target, (index) {
    final center = (index + 0.5) * scale;
    final start = math.max(0, (center - reach + 0.5).floor());
    final end = math.min(source, (center + reach + 0.5).floor());
    final weights = Float64List(end - start);
    var total = 0.0;
    for (var i = 0; i < weights.length; i++) {
      final distance = ((start + i + 0.5 - center) / reach).abs();
      total += weights[i] = math.max(0, 1 - distance);
    }
    for (var i = 0; i < weights.length; i++) {
      weights[i] /= total;
    }
    return _Span(start, weights);
  });
}
