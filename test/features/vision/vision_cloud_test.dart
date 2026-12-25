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
    'calls the vision endpoints, parses fixtures, and enforces matrix',
    () async {
      final h = buildVisionHarness(allVisionSuccessReplies());

      final calls = <Future<Result<Object>> Function()>[
        () =>
            DescribeCloudProcessor(h.runner, h.api).process(sampleVisionImage),
        () =>
            CurrencyCloudProcessor(h.runner, h.api).process(sampleVisionImage),
      ];
      for (final call in calls) {
        expect((await call()).isSuccess, isTrue);
      }
      expect(h.adapter.to(ApiPaths.visionDescribe).single.data, {
        ApiKeys.imageBase64: startsWith(ImageDataUri.jpegPrefix),
      });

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

  test('the server is asked after a weak answer of the phone model', () async {
    final h = buildVisionHarness(allVisionSuccessReplies());
    h.env.readyModels = {ExecutionFeature.currency};
    final currency = CurrencyCloudProcessor(h.runner, h.api);
    expect((await currency.process(sampleVisionImage)).isSuccess, isTrue);

    h.env.isOnline = false;
    expect((await currency.process(sampleVisionImage)).isSuccess, isFalse);
    expect(h.adapter.to(ApiPaths.visionCurrency).length, 1);
  });
}
