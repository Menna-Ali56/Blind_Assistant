import 'package:get_it/get_it.dart';

import '../../../core/di/di_module.dart';
import '../../../core/errors/handlers/error_logger.dart';
import '../../../core/errors/supervisors/error_supervisor.dart';
import '../../../core/output/output_coordinator.dart';
import '../../../core/output/output_module.dart';
import '../contracts/navigation_cache.dart';
import '../contracts/navigation_repository.dart';
import '../data/cache/file_navigation_cache.dart';
import '../data/processors/navigation_cloud_processor.dart';
import '../data/repositories/cached_navigation_repository.dart';
import '../presentation/cubit/navigation_cubit.dart';
import '../presentation/navigation_effect_runner.dart';
import '../presentation/navigation_voice.dart';

/// Registers navigation cache repository and cubit factory
class NavigationFlowModule implements DiModule {
  const NavigationFlowModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    if (!locator.isRegistered<NavigationCache>()) {
      locator.registerLazySingleton<NavigationCache>(
        () => FileNavigationCache(
          logger: locator.isRegistered<ErrorLogger>()
              ? locator<ErrorLogger>()
              : const ErrorLogger(),
        ),
      );
    }
    if (!locator.isRegistered<NavigationRepository>()) {
      locator.registerLazySingleton<NavigationRepository>(
        () => CachedNavigationRepository(
          processor: locator<NavigationCloudProcessor>(),
          cache: locator<NavigationCache>(),
          logger: locator.isRegistered<ErrorLogger>()
              ? locator<ErrorLogger>()
              : const ErrorLogger(),
        ),
      );
    }
    if (!locator.isRegistered<NavigationCubit>()) {
      locator.registerFactory<NavigationCubit>(
        () => NavigationCubit(
          runner: NavigationEffectRunner(
            repository: locator<NavigationRepository>(),
            voice: NavigationVoice(
              output: locator<OutputCoordinator>(),
              languageCode: languageCode,
            ),
            supervisor: locator<ErrorSupervisor>(),
          ),
        ),
      );
    }
  }
}
