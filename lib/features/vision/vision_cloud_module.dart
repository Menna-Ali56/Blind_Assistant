import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../core/di/di_module.dart';
import '../../core/errors/handlers/error_handler.dart';
import '../../core/execution/execution_router.dart';
import '../../core/network/image_payload_encoder.dart';
import 'data/processors/vision_cloud_runner.dart';
import 'data/processors/vision_processors.dart';
import 'data/remote/vision_api.dart';

class VisionCloudModule implements DiModule {
  const VisionCloudModule();

  @override
  void register(GetIt locator) {
    if (!locator.isRegistered<VisionApi>()) {
      locator.registerLazySingleton<VisionApi>(() => VisionApi(locator<Dio>()));
    }
    if (!locator.isRegistered<VisionCloudRunner>()) {
      locator.registerLazySingleton<VisionCloudRunner>(
        () => VisionCloudRunner(
          router: locator<ExecutionRouter>(),
          encoder: locator<ImagePayloadEncoder>(),
          errors: locator<ErrorHandler>(),
        ),
      );
    }
    if (!locator.isRegistered<DescribeCloudProcessor>()) {
      locator
        ..registerLazySingleton<DescribeCloudProcessor>(
          () => DescribeCloudProcessor(
            locator<VisionCloudRunner>(),
            locator<VisionApi>(),
          ),
        )
        ..registerLazySingleton<CurrencyCloudProcessor>(
          () => CurrencyCloudProcessor(
            locator<VisionCloudRunner>(),
            locator<VisionApi>(),
          ),
        )
        ..registerLazySingleton<ColorCloudProcessor>(
          () => ColorCloudProcessor(
            locator<VisionCloudRunner>(),
            locator<VisionApi>(),
          ),
        )
        ..registerLazySingleton<TrafficSignCloudProcessor>(
          () => TrafficSignCloudProcessor(
            locator<VisionCloudRunner>(),
            locator<VisionApi>(),
          ),
        )
        ..registerLazySingleton<FaceExpressionCloudProcessor>(
          () => FaceExpressionCloudProcessor(
            locator<VisionCloudRunner>(),
            locator<VisionApi>(),
          ),
        )
        ..registerLazySingleton<ObstacleCloudProcessor>(
          () => ObstacleCloudProcessor(
            locator<VisionCloudRunner>(),
            locator<VisionApi>(),
          ),
        );
    }
  }
}
