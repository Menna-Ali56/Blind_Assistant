import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../di/di_module.dart';
import 'remote_task_api.dart';
import 'remote_task_poller.dart';

class RemoteTasksModule implements DiModule {
  const RemoteTasksModule();

  @override
  void register(GetIt locator) {
    if (!locator.isRegistered<RemoteTaskApi>()) {
      locator.registerLazySingleton<RemoteTaskApi>(
        () => RemoteTaskApi(locator<Dio>()),
      );
    }
    if (!locator.isRegistered<RemoteTaskPoller>()) {
      locator.registerLazySingleton<RemoteTaskPoller>(
        () => RemoteTaskPoller(locator<RemoteTaskApi>()),
      );
    }
  }
}
