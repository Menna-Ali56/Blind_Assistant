import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../core/di/di_module.dart';
import '../core/execution/feature_switches.dart';
import '../core/navigation/redirect_chain.dart';
import '../core/navigation/router_factory.dart';
import '../core/network/server_address.dart';
import '../core/output/output_module.dart';
import '../features/camera_capture/camera_capture.dart';
import '../features/cane_disclaimer/cane_disclaimer.dart';
import '../features/consent/consent.dart';
import '../features/currency/presentation/currency_result_route.dart';
import '../features/dev_tools/dev_tools_constants.dart';
import '../features/dev_tools/dev_tools_route.dart';
import '../features/navigation/navigation_route.dart';
import '../features/object_detection/object_detection_route.dart';
import '../features/permissions/permissions.dart';
import '../features/qr_scanner/qr_scanner_route.dart';
import '../features/scene_description/scene_description_route.dart';
import '../features/settings/server_address_route.dart';
import '../features/walking_route/walking_route_route.dart';
import 'app_pages.dart';

class NavigationModule implements DiModule {
  const NavigationModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    locator.registerLazySingleton<GoRouter>(
      () => buildRouter(
        appPage,
        extraRoutes: [
          permissionsRoute(),
          consentRoute(),
          caneDisclaimerRoute(),
          settingsRoute(),
          cameraCaptureRoute(),
          liveDetectionRoute(),
          obstacleWarningsRoute(),
          sceneDescriptionRoute(),
          photoQuestionRoute(),
          currencyResultRoute(),
          navigationRoute(),
          walkingRouteRoute(),
          qrScannerRoute(),
          if (kDebugMode) devToolsRoute(),
        ],
        redirect: chainRedirects([
          permissionsRedirect(locator<PermissionsCubit>()),
          consentRedirect(
            locator<ConsentCubit>(),
            skipPaths: const {permissionsPath},
          ),
          caneDisclaimerRedirect(
            locator<MobilityGate>(),
            guardedPaths: const {
              ...walkingPaths,
              if (FeatureSwitches.walkingRoutes) walkingRoutePath,
            },
          ),
          if (locator.isRegistered<ServerAddress>())
            serverAddressRedirect(
              locator<ServerAddress>(),
              skipPaths: const {
                permissionsPath,
                consentPath,
                DisclaimerSettings.path,
                DevToolsConstants.devToolsPath,
                DevToolsConstants.voiceLabPath,
                DevToolsConstants.navigationLabPath,
                DevToolsConstants.modelsPath,
              },
              onRedirect: () =>
                  speakServerAddressRequired(languageCode: languageCode),
            ),
        ]),
      ),
      dispose: (router) => router.dispose(),
    );
  }
}
