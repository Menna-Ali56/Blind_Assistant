import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../core/di/cubit_registration.dart';
import '../../core/di/di_module.dart';
import '../../core/errors/handlers/error_handler.dart';
import '../../core/errors/supervisors/error_supervisor.dart';
import '../../core/execution/execution_router.dart';
import '../../core/execution/feature_switches.dart';
import '../../core/network/connectivity_monitor.dart';
import '../../core/output/output.dart';
import '../../core/storage/secure_store.dart';
import '../permissions/permissions.dart';
import 'contracts/saved_walk.dart';
import 'contracts/walk_positions.dart';
import 'contracts/walking_route_service.dart';
import 'data/cloud_walking_route_service.dart';
import 'data/platform_walk_positions.dart';
import 'data/secure_saved_walk.dart';
import 'data/waiting_walking_route_service.dart';
import 'presentation/walking_route_cubit.dart';
import 'presentation/walking_route_voice.dart';

class WalkingRouteModule implements DiModule {
  const WalkingRouteModule({
    this.languageCode = defaultLanguageCode,
    this.isReady = FeatureSwitches.walkingRoutes,
  });

  final String Function() languageCode;
  final bool isReady;

  @override
  void register(GetIt locator) {
    locator
      ..registerLazySingleton<WalkingRouteService>(
        () => isReady
            ? CloudWalkingRouteService(
                dio: locator<Dio>(),
                router: locator<ExecutionRouter>(),
                errors: locator<ErrorHandler>(),
                languageCode: languageCode,
              )
            : const WaitingWalkingRouteService(),
      )
      ..registerLazySingleton<WalkPositions>(PlatformWalkPositions.new)
      ..registerLazySingleton<SavedWalk>(
        () => SecureSavedWalk(locator<SecureStore>()),
      )
      ..registerCubit<WalkingRouteCubit>(
        (l) => WalkingRouteCubit(
          service: l<WalkingRouteService>(),
          positions: l<WalkPositions>(),
          store: l<SavedWalk>(),
          voice: WalkingRouteVoice(
            output: l<OutputCoordinator>(),
            languageCode: languageCode,
          ),
          supervisor: l<ErrorSupervisor>(),
          askLocation: () =>
              l<PermissionsCubit>().request(PermissionKind.location),
          online: l<ConnectivityMonitor>().changes,
        ),
      );
  }
}
