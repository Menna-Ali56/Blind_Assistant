import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/inference/inference_results.dart';
import 'package:baseer/core/network/api_config.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:baseer/core/network/image_data_uri.dart';
import 'package:baseer/features/vision/data/processors/vision_processors.dart';
import 'package:flutter_test/flutter_test.dart';

import 'vision_test_support.dart';

void main() {
  test(
    'calls all 6 vision endpoints, parses fixtures, and enforces matrix',
    () async {
      final h = buildVisionHarness(allVisionSuccessReplies());

      final calls = <Future<Result<Object>> Function()>[
        () =>
            DescribeCloudProcessor(h.runner, h.api).process(sampleVisionImage),
        () =>
            CurrencyCloudProcessor(h.runner, h.api).process(sampleVisionImage),
        () => ColorCloudProcessor(h.runner, h.api).process(sampleVisionImage),
        () => TrafficSignCloudProcessor(
          h.runner,
          h.api,
        ).process(sampleVisionImage),
        () => FaceExpressionCloudProcessor(
          h.runner,
          h.api,
        ).process(sampleVisionImage),
      ];
      for (final call in calls) {
        expect((await call()).isSuccess, isTrue);
      }
      expect(h.adapter.to(ApiPaths.visionDescribe).single.data, {
        ApiKeys.imageBase64: startsWith(ImageDataUri.jpegPrefix),
      });

      final obstacle = await ObstacleCloudProcessor(
        h.runner,
        h.api,
      ).process(sampleVisionImage);
      expect(
        ((obstacle as ResultFailure).failure as ExecutionFailure).reason,
        UnavailableReason.noLocalModel,
      );
      expect(
        (await h.api.obstacles('data:image/jpeg;base64,AA==')).hazardDetected,
        isTrue,
      );

      h.env.consent = false;
      final denied = await CurrencyCloudProcessor(
        h.runner,
        h.api,
      ).process(sampleVisionImage);
      expect(
        ((denied as ResultFailure<CurrencyResult>).failure as ExecutionFailure)
            .reason,
        UnavailableReason.consentMissing,
      );
    },
  );
}
