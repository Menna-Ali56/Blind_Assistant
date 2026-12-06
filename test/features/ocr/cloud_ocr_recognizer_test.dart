import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/network/api_config.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:baseer/core/network/image_data_uri.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/execution/fake_execution_environment.dart';
import '../../core/network/contract_files.dart';
import '../../core/network/route_adapter.dart';
import 'ocr_test_support.dart';

void main() {
  test('sends base64 image payload and maps OCR success fixture', () async {
    late RouteAdapter captured;
    final recognizer = buildOcrRecognizer(
      {
        ApiPaths.ocrRead: [
          RouteReply(200, {
            'success': true,
            'data': readNamedFixture('success', 'ocr.json'),
          }),
        ],
      },
      (a) => captured = a,
      lang: 'ar',
    );
    final doc = await recognizer.recognize(
      sampleOcrImage,
      lane: ExecutionLane.cloud,
    );
    final sent = captured.to(ApiPaths.ocrRead).single;
    expect(
      (sent.data! as Map)[ApiKeys.imageBase64],
      startsWith(ImageDataUri.jpegPrefix),
    );
    expect(doc.blocks.single.text, 'نص تجريبي');
  });

  test('maps OCR error codes and enforces consent policy', () async {
    final noText = buildOcrRecognizer({
      ApiPaths.ocrRead: [
        RouteReply(422, readNamedFixture('error', 'ERR_NO_TEXT_DETECTED')),
      ],
    }, null);
    await expectLater(
      noText.recognize(sampleOcrImage, lane: ExecutionLane.cloud),
      throwsA(isA<OcrException>().having((e) => e.code, 'code', 'ocr_no_text')),
    );

    for (final err in [
      ('ERR_IMAGE_BLURRY', 'image_blurry'),
      ('ERR_IMAGE_TOO_DARK', 'image_too_dark'),
      ('ERR_UNSUPPORTED_IMAGE_FORMAT', 'image_unsupported'),
      ('ERR_FILE_TOO_LARGE', 'image_too_large'),
      ('ERR_LOW_CONFIDENCE', 'low_confidence'),
    ]) {
      final recognizer = buildOcrRecognizer({
        ApiPaths.ocrRead: [RouteReply(422, readNamedFixture('error', err.$1))],
      }, null);
      await expectLater(
        recognizer.recognize(sampleOcrImage, lane: ExecutionLane.cloud),
        throwsA(isA<ApiFailure>().having((f) => f.messageKey, 'key', err.$2)),
      );
    }

    final noConsent = FakeExecutionEnvironment(consent: false);
    final gated = buildOcrRecognizer({}, null, env: noConsent);
    await expectLater(
      gated.recognize(sampleOcrImage, lane: ExecutionLane.cloud),
      throwsA(isA<ExecutionFailure>()),
    );
  });
}
