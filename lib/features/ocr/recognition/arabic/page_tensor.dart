import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'line_detection_settings.dart';

class PageTensor {
  const PageTensor(this.data, this.width, this.height);

  final Float32List data;
  final int width;
  final int height;

  List<int> get shape => [1, LineDetectionSettings.channels, height, width];
}

/// The whole page in the size the detection model takes, blue first
PageTensor pageTensor(img.Image page) {
  const limit = LineDetectionSettings.longestSide;
  final scale = math.min(1.0, limit / math.max(page.width, page.height));
  final width = _stepped(page.width * scale);
  final height = _stepped(page.height * scale);
  final small = img.copyResize(
    page,
    width: width,
    height: height,
    interpolation: img.Interpolation.linear,
  );
  final plane = width * height;
  final data = Float32List(LineDetectionSettings.channels * plane);
  for (final pixel in small) {
    final at = pixel.y * width + pixel.x;
    data[at] = _scaled(pixel.b, 0);
    data[plane + at] = _scaled(pixel.g, 1);
    data[2 * plane + at] = _scaled(pixel.r, 2);
  }
  return PageTensor(data, width, height);
}

int _stepped(double side) {
  const step = LineDetectionSettings.step;
  return math.max(step, (side / step).round() * step);
}

double _scaled(num value, int channel) =>
    (value / 255 - LineDetectionSettings.mean[channel]) /
    LineDetectionSettings.std[channel];
