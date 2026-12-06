import 'package:baseer/core/di/injector.dart';
import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/inference/inference_results.dart';
import 'package:baseer/features/navigation/data/processors/navigation_cloud_processor.dart';
import 'package:baseer/features/navigation/navigation_cloud_module.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_registry.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../core/execution/fake_execution_environment.dart';

void main() {
  test(
    'NavigationCloudModule resolves cleanly without registering QR command',
    () async {
      final locator = GetIt.asNewInstance()
        ..registerLazySingleton<Dio>(() => Dio())
        ..registerLazySingleton<ExecutionRouter>(
          () => ExecutionRouter(FakeExecutionEnvironment()),
        )
        ..registerLazySingleton<ErrorHandler>(ErrorHandler.new);
      configureDependencies(const [NavigationCloudModule()], locator: locator);
      expect(
        locator<NavigationCloudProcessor>(),
        isA<NavigationCloudProcessor>(),
      );
      expect(CommandRegistry().find(MobileAction.openCameraQr.code), isNull);
      await locator.reset();
    },
  );
}
