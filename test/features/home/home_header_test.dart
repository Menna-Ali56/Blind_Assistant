import 'package:baseer/features/home/presentation/texts/home_texts_en.dart';
import 'package:baseer/features/home/presentation/widgets/home_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../app/screen_checks.dart';

void main() {
  for (final hour in const [8, 13, 20]) {
    testWidgets('the greeting at $hour is whole at the largest text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final now = DateTime(2026, 1, 1, hour);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: HomeHeader(now: now)),
        ),
      );
      final greeting = englishHomeTexts.greetingFor(now);
      expect(find.text(greeting), findsOneWidget);
      expect(
        brokenWords(tester).where((text) => text.contains(greeting)),
        isEmpty,
      );
    });
  }
}
