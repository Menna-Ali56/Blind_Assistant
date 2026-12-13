import 'dart:typed_data';

enum FrameFormat { yuv420, bgra8888 }

class FramePlane {
  const FramePlane({
    required this.bytes,
    required this.bytesPerRow,
    this.bytesPerPixel = 1,
  });

  final Uint8List bytes;
  final int bytesPerRow;
  final int bytesPerPixel;
}

class CameraFrame {
  const CameraFrame({
    required this.format,
    required this.width,
    required this.height,
    required this.planes,
    required this.capturedAt,
    this.rotation = 0,
  });

  final FrameFormat format;
  final int width;
  final int height;
  final List<FramePlane> planes;
  final DateTime capturedAt;
  final int rotation;

  bool get isConsistent {
    if (width <= 0 || height <= 0) return false;
    return switch (format) {
      FrameFormat.bgra8888 =>
        planes.length == 1 && _fits(planes[0], width, height),
      FrameFormat.yuv420 =>
        planes.length == 3 &&
            _fits(planes[0], width, height) &&
            _fits(planes[1], (width + 1) ~/ 2, (height + 1) ~/ 2) &&
            _fits(planes[2], (width + 1) ~/ 2, (height + 1) ~/ 2),
    };
  }

  static bool _fits(FramePlane plane, int columns, int rows) {
    final last =
        (rows - 1) * plane.bytesPerRow + (columns - 1) * plane.bytesPerPixel;
    return plane.bytesPerRow > 0 && last < plane.bytes.length;
  }
}
