import 'package:baseer/core/errors/exceptions/exceptions.dart';
import 'package:baseer/features/camera/data/camera_error_codes.dart';
import 'package:baseer/features/camera/data/latest_frame_buffer.dart';
import 'package:flutter_test/flutter_test.dart';

import 'camera_test_support.dart';

Matcher _error(String code) =>
    throwsA(isA<AppCameraException>().having((e) => e.code, 'code', code));

void main() {
  const wait = Duration(seconds: 1);
  late LatestFrameBuffer buffer;

  setUp(() => buffer = LatestFrameBuffer());

  test('a waiting reader gets the next frame offered', () async {
    final pending = buffer.next(timeout: wait);
    final frame = testFrame();
    buffer.offer(frame);
    expect(await pending, same(frame));
    expect(buffer.delivered, 1);
    expect(buffer.dropped, 0);
  });

  test('keeps only the newest frame and counts the dropped ones', () async {
    final newest = testFrame(second: 3);
    buffer
      ..offer(testFrame())
      ..offer(testFrame(second: 1))
      ..offer(testFrame(second: 2))
      ..offer(newest);

    expect(await buffer.next(timeout: wait), same(newest));
    expect(buffer.offered, 4);
    expect(buffer.dropped, 3);
    expect(buffer.delivered, 1);
  });

  test('a frame is handed out once', () async {
    buffer.offer(testFrame());
    await buffer.next(timeout: wait);
    expect(
      buffer.next(timeout: const Duration(milliseconds: 20)),
      _error(CameraErrorCodes.frameTimeout),
    );
  });

  test('a timed out reader does not swallow the next frame', () async {
    await expectLater(
      buffer.next(timeout: const Duration(milliseconds: 20)),
      _error(CameraErrorCodes.frameTimeout),
    );
    final frame = testFrame();
    buffer.offer(frame);
    expect(await buffer.next(timeout: wait), same(frame));
  });

  test('reset fails the waiting reader and forgets the held frame', () async {
    final pending = buffer.next(timeout: wait);
    final failed = expectLater(pending, _error(CameraErrorCodes.notReady));
    buffer.reset();
    await failed;

    buffer.offer(testFrame());
    buffer.reset();
    expect(
      buffer.next(timeout: const Duration(milliseconds: 20)),
      _error(CameraErrorCodes.frameTimeout),
    );
  });

  test('remembers when the last frame arrived', () {
    expect(buffer.lastOfferedAt, isNull);
    buffer.offer(testFrame(second: 5));
    expect(
      buffer.lastOfferedAt,
      cameraTestTime.add(const Duration(seconds: 5)),
    );
  });

  test('a closed buffer ignores frames and refuses readers', () {
    buffer.close();
    buffer.offer(testFrame());
    expect(buffer.offered, 0);
    expect(buffer.next(timeout: wait), _error(CameraErrorCodes.notReady));
  });

  test('a second reader at the same time is refused', () {
    buffer.next(timeout: wait).ignore();
    expect(buffer.next(timeout: wait), throwsStateError);
  });
}
