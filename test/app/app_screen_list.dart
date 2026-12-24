import 'package:baseer/core/inference/currency_result.dart';
import 'package:baseer/core/navigation/app_destination.dart';
import 'package:baseer/features/camera_capture/camera_capture.dart';
import 'package:baseer/features/cane_disclaimer/cane_disclaimer.dart';
import 'package:baseer/features/consent/consent.dart';
import 'package:baseer/features/currency/presentation/currency_result_route.dart';
import 'package:baseer/features/dev_tools/dev_tools_constants.dart';
import 'package:baseer/features/navigation/navigation_route.dart';
import 'package:baseer/features/object_detection/object_detection_route.dart';
import 'package:baseer/features/permissions/permissions.dart';
import 'package:baseer/features/qr_scanner/qr_scanner_route.dart';
import 'package:baseer/features/scene_description/scene_description_route.dart';
import 'package:baseer/features/settings/settings_route.dart';
import 'package:baseer/features/walking_route/walking_route_route.dart';
import 'package:flutter/foundation.dart';

const CurrencyResult _money = CurrencyResult(
  currency: 'EGP',
  denomination: 200,
  condition: '',
  confidence: 0.9,
  spokenAnnouncement: '200',
);

/// Every screen of the app with what it needs to open
final Map<String, Object?> appScreens = {
  for (final item in AppDestination.values) item.path: null,
  settingsPath: null,
  cameraCapturePath: null,
  liveDetectionPath: null,
  obstacleWarningsPath: null,
  sceneDescriptionPath: null,
  currencyResultPath: _money,
  navigationPath: null,
  walkingRoutePath: null,
  photoQuestionPath: CapturedImage(
    bytes: Uint8List(1),
    capturedAt: DateTime(2026),
  ),
  qrScannerPath: null,
  DisclaimerSettings.path: null,
  permissionsPath: null,
  consentPath: null,
  DevToolsConstants.devToolsPath: null,
};
