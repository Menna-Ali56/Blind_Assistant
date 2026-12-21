import 'dart:typed_data';

import '../../camera/domain/entities/camera_frame.dart';

/// Gray pixels of a camera frame packed as opaque ARGB so a luminance source
/// can read them, sampled at 1/[step] size in both directions
class FrameLuma {
  const FrameLuma({
    required this.width,
    required this.height,
    required this.pixels,
  });

  final int width;
  final int height;
  final Int32List pixels;

  /// Null when the frame does not hold the planes its format promises
  static FrameLuma? of(CameraFrame frame, {int step = 1}) {
    if (step < 1 || !frame.isConsistent) return null;
    final width = frame.width ~/ step;
    final height = frame.height ~/ step;
    if (width <= 0 || height <= 0) return null;
    final pixels = Int32List(width * height);
    final plane = frame.planes.first;
    final bytes = plane.bytes;
    final isGray = frame.format == FrameFormat.yuv420;
    var out = 0;
    for (var y = 0; y < height; y++) {
      final row = y * step * plane.bytesPerRow;
      for (var x = 0; x < width; x++) {
        final at = row + x * step * plane.bytesPerPixel;
        final gray = isGray
            ? bytes[at]
            : (29 * bytes[at] + 150 * bytes[at + 1] + 77 * bytes[at + 2]) >> 8;
        pixels[out++] = 0xFF000000 | (gray << 16) | (gray << 8) | gray;
      }
    }
    return FrameLuma(width: width, height: height, pixels: pixels);
  }
}
