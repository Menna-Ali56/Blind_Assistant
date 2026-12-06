import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../core/di/di_module.dart';
import '../../core/errors/handlers/error_handler.dart';
import '../../core/execution/execution_router.dart';
import 'data/processors/navigation_cloud_processor.dart';
import 'data/remote/navigation_api.dart';

class NavigationCloudModule implements DiModule {
  const NavigationCloudModule();

  @override
  void register(GetIt locator) {
    if (!locator.isRegistered<NavigationApi>()) {
      locator.registerLazySingleton<NavigationApi>(
        () => NavigationApi(locator<Dio>()),
      );
    }
    if (!locator.isRegistered<NavigationCloudProcessor>()) {
      locator.registerLazySingleton<NavigationCloudProcessor>(
        () => NavigationCloudProcessor(
          router: locator<ExecutionRouter>(),
          api: locator<NavigationApi>(),
          errors: locator<ErrorHandler>(),
        ),
      );
    }
  }
}
