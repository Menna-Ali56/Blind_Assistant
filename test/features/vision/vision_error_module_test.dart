import 'package:baseer/core/di/injector.dart';
import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/inference/inference_results.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:baseer/core/network/image_data_uri.dart';
import 'package:baseer/core/network/image_payload_encoder.dart';
import 'package:baseer/features/vision/data/processors/vision_processors.dart';
import 'package:baseer/features/vision/data/remote/vision_api.dart';
import 'package:baseer/features/vision/vision_cloud_module.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_registry.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../core/execution/fake_execution_environment.dart';
import '../../core/network/contract_files.dart';
import '../../core/network/route_adapter.dart';
import 'vision_test_support.dart';

void main() {
  test(
    'maps error fixture and registers vision processors without voice commands',
    () async {
      final h = buildVisionHarness({
        ApiPaths.visionDescribe: [
          RouteReply(422, readNamedFixture('error', 'ERR_IMAGE_BLURRY')),
        ],
      });
      final res = await DescribeCloudProcessor(
        h.runner,
        h.api,
      ).process(sampleVisionImage);
      expect(
        res,
        isA<ResultFailure<SceneDescriptionResult>>().having(
          (r) => (r.failure as ApiFailure).messageKey,
          'key',
          'image_blurry',
        ),
      );

      final locator = GetIt.asNewInstance()
        ..registerLazySingleton<Dio>(() => Dio())
        ..registerLazySingleton<ExecutionRouter>(
          () => ExecutionRouter(FakeExecutionEnvironment()),
        )
        ..registerLazySingleton<ImagePayloadEncoder>(
          () => ImagePayloadEncoder(ImageDataUri(PassCompressor())),
        )
        ..registerLazySingleton<ErrorHandler>(ErrorHandler.new);
      configureDependencies(const [VisionCloudModule()], locator: locator);
      expect(locator<VisionApi>(), isA<VisionApi>());
      expect(locator<CurrencyCloudProcessor>(), isA<CurrencyCloudProcessor>());
      expect(
        CommandRegistry().find(MobileAction.openCameraCurrency.code),
        isNull,
      );
      await locator.reset();
    },
  );
}
