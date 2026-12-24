import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Which points of a page differ from the paper around them
///
/// Each point is compared with the mean of its neighbourhood, so a shadow over
/// half of the page does not count as ink
class InkMask {
  InkMask._(this.width, this.height, this.scale, this._ink);

  factory InkMask.of(img.Image page) {
    final small = page.width > _workWidth
        ? img.copyResize(
            page,
            width: _workWidth,
            interpolation: img.Interpolation.average,
          )
        : page;
    final width = small.width;
    final height = small.height;
    final gray = Uint8List(width * height);
    for (final pixel in small) {
      gray[pixel.y * width + pixel.x] = pixel.luminance.round();
    }
    final sums = _sums(gray, width, height);
    final ink = Uint8List(width * height);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final mean = _mean(sums, width, height, x, y);
        if ((gray[y * width + x] - mean).abs() > _contrast) {
          ink[y * width + x] = 1;
        }
      }
    }
    return InkMask._(width, height, page.width / width, ink);
  }

  static const int _workWidth = 1000;
  static const int _radius = 20;
  static const int _contrast = 28;

  final int width;
  final int height;

  /// Page points for one point of the mask
  final double scale;
  final Uint8List _ink;

  int inkInRow(int y) {
    var count = 0;
    for (var x = 0; x < width; x++) {
      count += _ink[y * width + x];
    }
    return count;
  }

  /// First and last column with ink between two rows
  (int, int)? inkSpan(int top, int bottom) {
    var left = width;
    var right = -1;
    for (var y = top; y < bottom; y++) {
      for (var x = 0; x < width; x++) {
        if (_ink[y * width + x] == 0) continue;
        if (x < left) left = x;
        if (x > right) right = x;
      }
    }
    return right < left ? null : (left, right + 1);
  }

  static Uint32List _sums(Uint8List gray, int width, int height) {
    final row = width + 1;
    final sums = Uint32List(row * (height + 1));
    for (var y = 1; y <= height; y++) {
      var line = 0;
      for (var x = 1; x <= width; x++) {
        line += gray[(y - 1) * width + x - 1];
        sums[y * row + x] = sums[(y - 1) * row + x] + line;
      }
    }
    return sums;
  }

  static double _mean(Uint32List sums, int width, int height, int x, int y) {
    final row = width + 1;
    final left = (x - _radius).clamp(0, width);
    final right = (x + _radius + 1).clamp(0, width);
    final top = (y - _radius).clamp(0, height);
    final bottom = (y + _radius + 1).clamp(0, height);
    final sum =
        sums[bottom * row + right] -
        sums[top * row + right] -
        sums[bottom * row + left] +
        sums[top * row + left];
    return sum / ((right - left) * (bottom - top));
  }
}
