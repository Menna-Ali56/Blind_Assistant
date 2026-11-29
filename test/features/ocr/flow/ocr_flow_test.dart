import 'package:baseer/core/errors/exceptions/ocr_exception.dart';
import 'package:baseer/core/errors/failures/execution_failure.dart';
import 'package:baseer/core/errors/failures/ocr_failure.dart';
import 'package:baseer/core/errors/failures/permission_failure.dart';
import 'package:baseer/core/execution/execution_lane.dart';
import 'package:baseer/features/ocr/contracts/ocr_document.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes_flow.dart';
import 'ocr_flow_harness.dart';

void main() {
  test('a clear photo with text is loaded and read', () async {
    final h = OcrFlowHarness(
      photos: [photo],
      metrics: [sharp],
      reads: [readableDocument],
    );

    await h.flow.start();

    expect(h.reading.calls, ['cancel', 'load', 'start']);
    expect(h.recognizer.lanes, [ExecutionLane.cloud]);
  });

  test('a blurry photo gets advice and the camera reopens', () async {
    final h = OcrFlowHarness(
      photos: [photo, photo],
      metrics: [blurry, sharp],
      reads: [readableDocument, readableDocument],
    );

    await h.flow.start();
    await pumpEventQueue();

    expect(h.source.captures, 2);
    expect(h.said('not clear'), isTrue);
    expect(h.reading.calls.last, 'start');
  });

  test('empty text and a no text error both ask for a retake', () async {
    final h = OcrFlowHarness(
      photos: [photo, photo, photo],
      metrics: [sharp, sharp, sharp],
      reads: [
        const OcrDocument(),
        const OcrException.noText(),
        readableDocument,
      ],
    );

    await h.flow.start();
    await pumpEventQueue();

    expect(h.source.captures, 3);
    expect(h.said('No text found'), isTrue);
    expect(h.reading.calls.last, 'start');
  });

  test('leaving the camera ends the flow silently', () async {
    final h = OcrFlowHarness(photos: [null]);

    await h.flow.start();

    expect(h.reading.calls, ['cancel']);
    expect(h.failures, isEmpty);
  });

  test('offline without a local model never opens the camera', () async {
    final h = OcrFlowHarness(environment: const FakeEnvironment(online: false));

    await h.flow.start();
    await pumpEventQueue();

    expect(h.source.captures, 0);
    expect(h.failures.single, isA<ExecutionFailure>());
  });

  test('a missing camera permission is reported after the camera', () async {
    final h = OcrFlowHarness(
      photos: [photo],
      metrics: [sharp],
      environment: const FakeEnvironment(permissions: {}),
    );

    await h.flow.start();
    await pumpEventQueue();

    expect(h.source.captures, 1);
    expect(h.failures.single, isA<PermissionFailure>());
    expect(h.recognizer.lanes, isEmpty);
  });

  test('a recognizer error is reported and nothing is read', () async {
    final h = OcrFlowHarness(
      photos: [photo],
      metrics: [sharp],
      reads: [const OcrException()],
    );

    await h.flow.start();
    await pumpEventQueue();

    expect(h.failures.single, isA<OcrFailure>());
    expect(h.reading.calls, ['cancel']);
  });
}
