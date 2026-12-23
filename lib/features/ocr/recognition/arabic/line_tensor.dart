import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'arabic_ocr_settings.dart';

class LineTensor {
  const LineTensor(this.data, this.width);

  final Float32List data;
  final int width;

  List<int> get shape => [
    1,
    ArabicOcrSettings.channels,
    ArabicOcrSettings.lineHeight,
    width,
  ];
}

/// One line scaled to the model height, blue first, empty space on the right
LineTensor lineTensor(img.Image line) {
  const height = ArabicOcrSettings.lineHeight;
  const maxWidth = ArabicOcrSettings.maxLineWidth;
  final scaled = (height * line.width / line.height).ceil();
  final used = math.min(scaled, maxWidth);
  final width = math.max(used, ArabicOcrSettings.minLineWidth);
  final small = img.copyResize(
    line,
    width: used,
    height: height,
    interpolation: img.Interpolation.linear,
  );
  final plane = width * height;
  final data = Float32List(ArabicOcrSettings.channels * plane);
  for (final pixel in small) {
    final at = pixel.y * width + pixel.x;
    data[at] = _scaled(pixel.b);
    data[plane + at] = _scaled(pixel.g);
    data[2 * plane + at] = _scaled(pixel.r);
  }
  return LineTensor(data, width);
}

double _scaled(num value) =>
    (value / 255 - ArabicOcrSettings.mean) / ArabicOcrSettings.std;
