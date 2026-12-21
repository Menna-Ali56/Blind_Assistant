import 'dart:typed_data';

import 'package:baseer/features/camera/domain/entities/camera_frame.dart';
import 'package:baseer/features/qr_scanner/data/frame_luma.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('converts a BGRA frame into opaque grayscale pixels', () {
    final frame = CameraFrame(
      format: FrameFormat.bgra8888,
      width: 1,
      height: 1,
      planes: [
        FramePlane(
          bytes: Uint8List.fromList([10, 20, 30, 255]),
          bytesPerRow: 4,
          bytesPerPixel: 4,
        ),
      ],
      capturedAt: DateTime(2026),
    );

    final result = FrameLuma.of(frame);

    expect(result, isNotNull);
    expect(result!.width, 1);
    expect(result.height, 1);
    expect(result.pixels[0] & 0xFFFFFFFF, 0xFF151515);
  });

  test('samples every second pixel when step is two', () {
    final frame = CameraFrame(
      format: FrameFormat.bgra8888,
      width: 2,
      height: 2,
      planes: [
        FramePlane(
          bytes: Uint8List.fromList([
            0,
            0,
            0,
            255,
            255,
            255,
            255,
            255,
            100,
            100,
            100,
            255,
            200,
            200,
            200,
            255,
          ]),
          bytesPerRow: 8,
          bytesPerPixel: 4,
        ),
      ],
      capturedAt: DateTime(2026),
    );

    final result = FrameLuma.of(frame, step: 2);

    expect(result, isNotNull);
    expect(result!.width, 1);
    expect(result.height, 1);
    expect(result.pixels[0] & 0xFFFFFFFF, 0xFF000000);
  });

  test('returns null for invalid steps and inconsistent frames', () {
    final frame = CameraFrame(
      format: FrameFormat.bgra8888,
      width: 1,
      height: 1,
      planes: const [],
      capturedAt: DateTime(2026),
    );

    expect(FrameLuma.of(frame, step: 0), isNull);
    expect(FrameLuma.of(frame), isNull);
  });
}
