import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/di/injector.dart';
import 'package:baseer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:baseer/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:baseer/features/theme/presentation/cubit/theme_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'app_screen_list.dart';
import 'screen_checks.dart';

const Map<String, Size> _sizes = {
  'small phone': Size(320, 568),
  'phone': Size(360, 740),
  'phone on its side': Size(740, 360),
  'small phone on its side': Size(568, 320),
  'tablet on its side': Size(1280, 800),
  'tablet': Size(800, 1280),
  'desktop': Size(1920, 1080),
};

void _resize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    for (final (language, scale) in const [
      (AppLanguage.arabic, 1.0),
      (AppLanguage.arabic, 2.0),
      (AppLanguage.english, 2.0),
    ]) {
      final words = language.name;
      testWidgets('every screen fits a $name at text size $scale in $words', (
        tester,
      ) async {
        _resize(tester, size);
        final app = AppHarness();
        await app.start(tester);
        await sl<SettingsCubit>().changeLanguage(language);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final problems = <String>[];
        for (final MapEntry(key: path, value: extra) in appScreens.entries) {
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
      for (final MapEntry(key: path, value: extra) in appScreens.entries) {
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
