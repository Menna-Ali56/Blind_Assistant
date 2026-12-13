import 'dart:typed_data';

import 'package:baseer/features/camera/domain/entities/camera_frame.dart';
import 'package:baseer/features/object_detection/data/frame_tensor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  const size = 4;

  Uint8List redPhoto() {
    final photo = img.Image(width: 8, height: 6);
    img.fill(photo, color: img.ColorRgb8(255, 0, 0));
    return img.encodePng(photo);
  }

  test('gives RGB planes from 0 to 1 at the model size', () {
    final tensor = frameTensor(redPhoto(), size: size)!;
    const plane = size * size;

    expect(tensor, hasLength(3 * plane));
    expect(tensor.sublist(0, plane), everyElement(closeTo(1, 1e-6)));
    expect(tensor.sublist(plane), everyElement(closeTo(0, 1e-6)));
  });

  test('gives null for bytes that are not a photo', () {
    expect(frameTensor(Uint8List.fromList([1, 2, 3]), size: size), isNull);
  });

  frameTests();
}

void frameTests() {
  const size = 4;
  const plane = size * size;

  // 2x2 BGRA frame: red, green on the top row and blue, white below
  CameraFrame bgra({int rotation = 0}) {
    final bytes = Uint8List.fromList([
      0,
      0,
      255,
      255,
      /**/ 0,
      255,
      0,
      255,
      255,
      0,
      0,
      255,
      /**/ 255,
      255,
      255,
      255,
    ]);
    return CameraFrame(
      format: FrameFormat.bgra8888,
      width: 2,
      height: 2,
      rotation: rotation,
      capturedAt: DateTime(2026),
      planes: [FramePlane(bytes: bytes, bytesPerRow: 8, bytesPerPixel: 4)],
    );
  }

  // channel values of the model pixel at column x row y
  List<double> pixel(Float32List tensor, int x, int y) {
    final at = y * size + x;
    return [tensor[at], tensor[plane + at], tensor[2 * plane + at]];
  }

  test('frame: upright BGRA frame keeps its corners', () {
    final tensor = frameToTensor(bgra(), size: size)!;
    expect(tensor, hasLength(3 * plane));
    expect(pixel(tensor, 0, 0), [1, 0, 0]);
    expect(pixel(tensor, 3, 0), [0, 1, 0]);
    expect(pixel(tensor, 0, 3), [0, 0, 1]);
    expect(pixel(tensor, 3, 3), [1, 1, 1]);
  });

  test('frame: rotation 90 turns the picture clockwise', () {
    final tensor = frameToTensor(bgra(rotation: 90), size: size)!;
    expect(pixel(tensor, 3, 0), [1, 0, 0]);
    expect(pixel(tensor, 3, 3), [0, 1, 0]);
    expect(pixel(tensor, 0, 0), [0, 0, 1]);
    expect(pixel(tensor, 0, 3), [1, 1, 1]);
  });

  test('frame: rotation 180 and 270 turn it further', () {
    final half = frameToTensor(bgra(rotation: 180), size: size)!;
    expect(pixel(half, 3, 3), [1, 0, 0]);
    expect(pixel(half, 0, 0), [1, 1, 1]);

    final back = frameToTensor(bgra(rotation: 270), size: size)!;
    expect(pixel(back, 0, 3), [1, 0, 0]);
    expect(pixel(back, 0, 0), [0, 1, 0]);
  });

  test('frame: YUV gives gray for neutral chroma and red for red', () {
    CameraFrame yuv(int y, int u, int v) => CameraFrame(
      format: FrameFormat.yuv420,
      width: 2,
      height: 2,
      capturedAt: DateTime(2026),
      planes: [
        FramePlane(bytes: Uint8List.fromList([y, y, y, y]), bytesPerRow: 2),
        FramePlane(bytes: Uint8List.fromList([u]), bytesPerRow: 1),
        FramePlane(bytes: Uint8List.fromList([v]), bytesPerRow: 1),
      ],
    );

    final gray = frameToTensor(yuv(128, 128, 128), size: size)!;
    expect(gray, everyElement(closeTo(128 / 255, 1e-6)));

    final red = frameToTensor(yuv(76, 85, 255), size: size)!;
    expect(red[0], closeTo(1, 0.02));
    expect(red[plane], closeTo(0, 0.02));
    expect(red[2 * plane], closeTo(0, 0.02));
  });

  test('frame: planes too small for the size give null', () {
    final short = CameraFrame(
      format: FrameFormat.bgra8888,
      width: 2,
      height: 2,
      capturedAt: DateTime(2026),
      planes: [FramePlane(bytes: Uint8List(4), bytesPerRow: 8)],
    );
    expect(frameToTensor(short, size: size), isNull);
  });
}
