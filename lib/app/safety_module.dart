import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../core/di/di_module.dart';
import '../core/errors/errors.dart';
import '../core/navigation/app_destination.dart';
import '../core/output/output.dart';
import '../core/safety/safety.dart';
import '../core/tasks/task_controller.dart';

class SafetyModule implements DiModule {
  const SafetyModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  /// The same words the app says when it finds the silence itself
  String _stalled() => ErrorPresentation.from(
    const StallFailure(),
    languageCode: languageCode(),
  ).spoken;

  @override
  void register(GetIt locator) {
    locator
      ..registerLazySingleton<ScreenAwake>(PlatformScreenAwake.new)
      ..registerLazySingleton<OutsideGuard>(
        () =>
            PlatformOutsideGuard(message: _stalled, languageCode: languageCode),
      )
      ..registerLazySingleton<SafetyWatchdog>(
        () => SafetyWatchdog(
          supervisor: locator<ErrorSupervisor>(),
          outside: locator<OutsideGuard>(),
        ),
        dispose: (watchdog) => watchdog.stop(),
      )
      ..registerLazySingleton<SafeStateGuard>(
        () => SafeStateGuard(
          supervisor: locator<ErrorSupervisor>(),
          tasks: locator<TaskController>(),
          goHome: () => locator<GoRouter>().go(AppDestination.initial.path),
        ),
        dispose: (guard) => guard.stop(),
      );
  }
}
