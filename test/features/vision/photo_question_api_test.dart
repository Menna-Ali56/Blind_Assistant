import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/inference/photo_answer.dart';
import 'package:baseer/core/network/api_config.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:baseer/core/network/image_data_uri.dart';
import 'package:baseer/core/network/image_payload_encoder.dart';
import 'package:baseer/features/scene_description/data/cloud_photo_questions.dart';
import 'package:baseer/features/vision/data/processors/vision_cloud_runner.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/execution/fake_execution_environment.dart';
import '../../core/network/route_adapter.dart';
import 'vision_test_support.dart';

void main() {
  test('sends the photo with the question and reads the answer', () async {
    final h = buildVisionHarness({
      ApiPaths.visionAsk: [
        const RouteReply(200, {
          'success': true,
          'data': {'answer': 'It is blue.', 'confidence': 0.8},
        }),
      ],
    });
    final service = CloudPhotoQuestions(
      runner: h.runner,
      api: h.api,
      languageCode: () => 'en',
    );

    final result = await service.ask(sampleVisionImage, 'What colour?');

    expect(
      (result as ResultSuccess<PhotoAnswer>).data,
      const PhotoAnswer(answer: 'It is blue.', confidence: 0.8),
    );
    expect(h.adapter.to(ApiPaths.visionAsk).single.data, {
      ApiKeys.imageBase64: startsWith(ImageDataUri.jpegPrefix),
      ApiKeys.question: 'What colour?',
      ApiKeys.language: 'en',
    });
  });

  test('nothing is sent without photo consent', () async {
    final h = buildVisionHarness(const {});
    h.env.consent = false;
    final service = CloudPhotoQuestions(
      runner: h.runner,
      api: h.api,
      languageCode: () => 'en',
    );

    final result = await service.ask(sampleVisionImage, 'What colour?');

    expect(result, isA<ResultFailure<PhotoAnswer>>());
    expect(h.adapter.to(ApiPaths.visionAsk), isEmpty);
  });

  test('a phone only decision is a typed failure and not a crash', () async {
    final runner = VisionCloudRunner(
      router: ExecutionRouter(
        FakeExecutionEnvironment(
          isOnline: false,
          readyModels: {ExecutionFeature.currency},
        ),
      ),
      encoder: ImagePayloadEncoder(ImageDataUri(PassCompressor())),
      errors: const ErrorHandler(),
    );

    final result = await runner.run<String>(
      feature: ExecutionFeature.currency,
      image: sampleVisionImage,
      call: (_) async => 'sent',
    );

    expect((result as ResultFailure<String>).failure, isA<ModelFailure>());
  });
}
