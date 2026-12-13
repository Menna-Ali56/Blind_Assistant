import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../camera/domain/entities/camera_frame.dart';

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

/// Same tensor as [frameTensor] but straight from a live camera frame
///
/// Turns the frame upright and stretches it to a square by sampling the
/// nearest pixel, so no full size picture is ever built. Gives null when the
/// planes do not fit the size the frame claims.
Float32List? frameToTensor(
  CameraFrame frame, {
  int size = DetectorSettings.inputSize,
}) {
  if (!frame.isConsistent) return null;
  final turns = ((frame.rotation % 360) + 360) % 360 ~/ 90;
  final sideways = turns.isOdd;
  final upWidth = sideways ? frame.height : frame.width;
  final upHeight = sideways ? frame.width : frame.height;
  final plane = size * size;
  final tensor = Float32List(DetectorSettings.channels * plane);
  final columns = List<int>.generate(size, (x) => (x + 0.5) * upWidth ~/ size);
  for (var y = 0; y < size; y++) {
    final upY = (y + 0.5) * upHeight ~/ size;
    for (var x = 0; x < size; x++) {
      final upX = columns[x];
      final (srcX, srcY) = switch (turns) {
        1 => (upY, frame.height - 1 - upX),
        2 => (frame.width - 1 - upX, frame.height - 1 - upY),
        3 => (frame.width - 1 - upY, upX),
        _ => (upX, upY),
      };
      final at = y * size + x;
      final (r, g, b) = _rgbAt(frame, srcX, srcY);
      tensor[at] = r / 255;
      tensor[plane + at] = g / 255;
      tensor[2 * plane + at] = b / 255;
    }
  }
  return tensor;
}

(int, int, int) _rgbAt(CameraFrame frame, int x, int y) {
  final first = frame.planes[0];
  if (frame.format == FrameFormat.bgra8888) {
    final at = y * first.bytesPerRow + x * 4;
    final bytes = first.bytes;
    return (bytes[at + 2], bytes[at + 1], bytes[at]);
  }
  final u = frame.planes[1];
  final v = frame.planes[2];
  final luma = first.bytes[y * first.bytesPerRow + x].toDouble();
  final blue = u.bytes[(y >> 1) * u.bytesPerRow + (x >> 1) * u.bytesPerPixel];
  final red = v.bytes[(y >> 1) * v.bytesPerRow + (x >> 1) * v.bytesPerPixel];
  final cb = blue - 128;
  final cr = red - 128;
  return (
    _byte(luma + 1.402 * cr),
    _byte(luma - 0.344136 * cb - 0.714136 * cr),
    _byte(luma + 1.772 * cb),
  );
}

int _byte(double value) => value.clamp(0, 255).round();
