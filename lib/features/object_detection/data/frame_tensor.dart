import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'detector_settings.dart';

/// Stretches the photo to a square with RGB values from 0 to 1 in CHW order
Float32List? frameTensor(
  Uint8List encoded, {
  int size = DetectorSettings.inputSize,
}) {
  final decoded = img.decodeImage(encoded);
  if (decoded == null) return null;
  final resized = img.copyResize(
    img.bakeOrientation(decoded),
    width: size,
    height: size,
    interpolation: img.Interpolation.linear,
  );
  final plane = size * size;
  final tensor = Float32List(DetectorSettings.channels * plane);
  for (final pixel in resized) {
    final at = pixel.y * size + pixel.x;
    tensor[at] = pixel.rNormalized.toDouble();
    tensor[plane + at] = pixel.gNormalized.toDouble();
    tensor[2 * plane + at] = pixel.bNormalized.toDouble();
  }
  return tensor;
}
