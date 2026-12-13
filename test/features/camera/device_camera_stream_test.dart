import 'package:baseer/core/errors/exceptions/exceptions.dart';
import 'package:baseer/features/camera/data/camera_error_codes.dart';
import 'package:baseer/features/camera/domain/entities/camera_status.dart';
import 'package:flutter_test/flutter_test.dart';

import 'camera_test_support.dart';

Matcher _error(String code) =>
    throwsA(isA<AppCameraException>().having((e) => e.code, 'code', code));

void main() {
  late CameraHarness harness;

  setUp(() async {
    harness = CameraHarness();
    await harness.service.open();
  });

  test('first nextFrame starts the stream and gives the frame', () async {
    final pending = harness.service.nextFrame();
    await pumpEventQueue();
    expect(harness.driver.streamStarts, 1);

    final frame = testFrame();
    harness.driver.sink!(frame);
    expect(await pending, same(frame));
    expect(harness.service.status, CameraStatus.ready);
  });

  test('the stream starts once and stays on between frames', () async {
    final first = harness.service.nextFrame();
    await pumpEventQueue();
    harness.driver.sink!(testFrame());
    await first;

    final second = harness.service.nextFrame();
    await pumpEventQueue();
    harness.driver.sink!(testFrame(second: 1));
    await second;

    expect(harness.driver.streamStarts, 1);
  });

  test('frames that nobody asked for are dropped, the newest wins', () async {
    final first = harness.service.nextFrame();
    await pumpEventQueue();
    harness.driver.sink!(testFrame());
    await first;

    final sink = harness.driver.sink!;
    final newest = testFrame(second: 3);
    sink(testFrame(second: 1));
    sink(testFrame(second: 2));
    sink(newest);

    expect(await harness.service.nextFrame(), same(newest));
  });

  test('nextFrame before open throws not ready', () async {
    await harness.service.dispose();
    expect(harness.service.nextFrame(), _error(CameraErrorCodes.notReady));
    expect(harness.driver.streamStarts, 0);
  });

  test('a silent camera times out', () {
    expect(
      harness.service.nextFrame(timeout: const Duration(milliseconds: 20)),
      _error(CameraErrorCodes.frameTimeout),
    );
  });

  test('a stream that cannot start throws and can be tried again', () async {
    harness.driver.streamError = StateError('no stream');
    await expectLater(
      harness.service.nextFrame(),
      throwsA(isA<AppCameraException>()),
    );

    harness.driver.streamError = null;
    final pending = harness.service.nextFrame();
    await pumpEventQueue();
    harness.driver.sink!(testFrame());
    await pending;
    expect(harness.driver.streamStarts, 2);
  });

  test('pause stops the stream and fails the waiting reader', () async {
    final pending = harness.service.nextFrame();
    final failed = expectLater(pending, _error(CameraErrorCodes.notReady));
    await pumpEventQueue();

    await harness.service.pause();
    await failed;
    expect(harness.driver.streamStops, 1);
    expect(harness.driver.closes, 1);
    expect(harness.service.status, CameraStatus.paused);
  });

  test('resume brings the stream back on the next nextFrame', () async {
    final first = harness.service.nextFrame();
    await pumpEventQueue();
    harness.driver.sink!(testFrame());
    await first;

    await harness.service.pause();
    await harness.service.resume();
    final again = harness.service.nextFrame();
    await pumpEventQueue();
    expect(harness.driver.streamStarts, 2);
    harness.driver.sink!(testFrame(second: 1));
    await again;
  });

  test('dispose stops the stream before closing the camera', () async {
    final pending = harness.service.nextFrame();
    await pumpEventQueue();
    harness.driver.sink!(testFrame());
    await pending;

    await harness.service.dispose();
    expect(harness.driver.streamStops, 1);
    expect(harness.driver.closes, 1);
  });
}
