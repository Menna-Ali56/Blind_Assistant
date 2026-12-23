import 'package:baseer/core/di/injector.dart';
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
import 'package:baseer/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:baseer/features/theme/presentation/cubit/theme_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'screen_checks.dart';

const Map<String, Size> _sizes = {
  'small phone': Size(320, 568),
  'phone': Size(360, 740),
  'phone on its side': Size(740, 360),
  'tablet': Size(800, 1280),
  'desktop': Size(1920, 1080),
};

const CurrencyResult _money = CurrencyResult(
  currency: 'EGP',
  denomination: 200,
  condition: '',
  confidence: 0.9,
  spokenAnnouncement: '200',
);

final Map<String, Object?> _screens = {
  for (final item in AppDestination.values) item.path: null,
  settingsPath: null,
  cameraCapturePath: null,
  liveDetectionPath: null,
  obstacleWarningsPath: null,
  sceneDescriptionPath: null,
  currencyResultPath: _money,
  navigationPath: null,
  qrScannerPath: null,
  DisclaimerSettings.path: null,
  permissionsPath: null,
  consentPath: null,
  DevToolsConstants.devToolsPath: null,
};

void _resize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    for (final scale in const [1.0, 2.0]) {
      testWidgets('every screen fits a $name at text size $scale', (
        tester,
      ) async {
        _resize(tester, size);
        final app = AppHarness();
        await app.start(tester);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final problems = <String>[];
        for (final MapEntry(key: path, value: extra) in _screens.entries) {
          await app.open(tester, path, extra: extra);
          final error = tester.takeException();
          if (error != null) problems.add('$path $error');
          final cut = cutTexts(tester);
          if (cut.isNotEmpty) problems.add('$path cut text $cut');
          final outside = sideOverflow(tester, size);
          if (outside.isNotEmpty) problems.add('$path outside $outside');
        }
        await app.stop(tester);
        expect(problems, isEmpty);
      });
    }
  }

  for (final variant in ThemeVariant.values) {
    testWidgets('every screen meets the guidelines in ${variant.name}', (
      tester,
    ) async {
      _resize(tester, const Size(411, 2400));
      final handle = tester.ensureSemantics();
      final app = AppHarness();
      await app.start(tester);
      final problems = <String>[];
      for (final MapEntry(key: path, value: extra) in _screens.entries) {
        // opening the settings applies the saved theme again
        sl<ThemeCubit>().selectVariant(variant);
        await app.open(tester, path, extra: extra);
        for (final guideline in [
          labeledTapTargetGuideline,
          androidTapTargetGuideline,
          textContrastGuideline,
        ]) {
          final result = await guideline.evaluate(tester);
          if (!result.passed) problems.add('$path ${result.reason}');
        }
      }
      handle.dispose();
      await app.stop(tester);
      expect(problems, isEmpty);
    });
  }

  testWidgets('the app runs in Arabic from right to left', (tester) async {
    final app = AppHarness();
    await app.start(tester);
    final context = tester.element(find.byType(NavigationBar));
    expect(Localizations.localeOf(context).languageCode, 'ar');
    expect(Directionality.of(context), TextDirection.rtl);
    expect(find.text('الرئيسية'), findsOneWidget);
    await app.stop(tester);
  });
}
