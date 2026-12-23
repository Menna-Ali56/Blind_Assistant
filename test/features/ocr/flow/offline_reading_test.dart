import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/errors/messages/error_messages_en.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/features/ocr/contracts/ocr_document.dart';
import 'package:baseer/features/ocr/data/remote/routed_ocr_recognizer.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes_flow.dart';
import 'ocr_flow_harness.dart';

const Failure _busy = ApiFailure(
  errorCode: 'ERR_SERVICE_UNAVAILABLE',
  messageKey: 'service_unavailable',
  retryHint: RetryHint.sameRequest,
  statusCode: 503,
);

void main() {
  for (final failure in const <Failure>[
    ServerAddressMissingFailure(),
    NetworkFailure(),
    TimeoutFailure(),
    _busy,
  ]) {
    test('the phone reads the page after ${failure.code}', () async {
      final local = FakeRecognizer([readableDocument]);
      final routed = RoutedOcrRecognizer(
        local: local,
        cloud: FakeRecognizer([failure]),
      );
      final read = await routed.recognize(photo, lane: ExecutionLane.cloud);
      expect(read, readableDocument);
      expect(local.lanes, [ExecutionLane.local]);
    });
  }

  test('an answer of the server that says no is not hidden', () async {
    final routed = RoutedOcrRecognizer(
      local: FakeRecognizer([readableDocument]),
      cloud: FakeRecognizer([ApiFailure.fromCode('ERR_CONSENT_REQUIRED')]),
    );
    await expectLater(
      routed.recognize(photo, lane: ExecutionLane.cloud),
      throwsA(isA<ApiFailure>()),
    );
  });

  test('an Arabic page without the server is explained', () async {
    final harness = OcrFlowHarness(
      photos: [photo, null],
      reads: const [OcrDocument(latinOnly: true)],
      metrics: const [sharp],
    );
    await harness.flow.start();
    await pumpEventQueue();
    expect(harness.said(englishErrorMessages['ocr_no_latin_text']!), isTrue);
  });
}
