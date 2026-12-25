import 'package:baseer/core/inference/currency_result.dart';
import 'package:baseer/core/navigation/app_destination.dart';
import 'package:baseer/features/currency/presentation/currency_result_route.dart';
import 'package:baseer/features/home/domain/entities/home_quick_action.dart';
import 'package:baseer/features/home/presentation/texts/home_texts_lookup.dart';
import 'package:baseer/features/navigation/navigation_route.dart';
import 'package:baseer/features/object_detection/object_detection_route.dart';
import 'package:baseer/features/scene_description/scene_description_route.dart';
import 'package:baseer/features/voice_assistant/presentation/texts/voice_assistant_texts_ar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

final RegExp _latin = RegExp('[A-Za-z]');

const CurrencyResult _money = CurrencyResult(
  currency: 'EGP',
  denomination: 50,
  condition: '',
  confidence: 0.9,
  spokenAnnouncement: '50',
);

Iterable<String> _shown(WidgetTester tester) => tester
    .widgetList<RichText>(find.byType(RichText))
    .where((item) => item.text.style?.fontFamily != 'MaterialIcons')
    .map((item) => item.text.toPlainText());

void main() {
  late AppHarness app;
  setUp(() => app = AppHarness());

  testWidgets('the home screen speaks Arabic and offers built features', (
    tester,
  ) async {
    await app.start(tester);
    final texts = homeTextsFor('ar');
    expect(_shown(tester).where(_latin.hasMatch), isEmpty);
    expect(shownHomeActions.map((item) => item.card), [
      for (final card in HomeCard.values)
        if (card != HomeCard.walkTo) card,
    ]);
    for (final card in HomeCard.values) {
      expect(texts.card(card).title, isNotEmpty);
    }
    await app.stop(tester);
  });

  testWidgets('home card titles grow with the text size', (tester) async {
    await app.start(tester);
    final title = find.text(homeTextsFor('ar').card(HomeCard.money).title);
    double size() {
      final box = tester.getRect(title);
      return box.width * box.height;
    }

    final normal = size();
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await app.settle(tester);

    expect(
      find.ancestor(of: title, matching: find.byType(FittedBox)),
      findsNothing,
    );
    expect(size(), greaterThan(normal * 1.9));
    await app.stop(tester);
  });

  testWidgets('screens that speak have no live region', (tester) async {
    final handle = tester.ensureSemantics();
    await app.start(tester);
    for (final path in [
      AppDestination.initial.path,
      AppDestination.assistant.path,
      sceneDescriptionPath,
      navigationPath,
      liveDetectionPath,
      currencyResultPath,
    ]) {
      await app.open(tester, path, extra: _money);
      final live = find.semantics.byPredicate(
        (node) => node.flagsCollection.isLiveRegion,
      );
      expect(live.evaluate(), isEmpty, reason: path);
    }
    handle.dispose();
    await app.stop(tester);
  });

  testWidgets('the assistant opens without a wake word error or hint', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await app.start(tester);
    await app.open(tester, AppDestination.assistant.path);
    const texts = arabicVoiceAssistantTexts;

    expect(find.text(texts.idleStandbyHint), findsNothing);
    expect(find.textContaining('يا بصير'), findsNothing);
    expect(app.channel.spoken, isEmpty);
    for (final label in [texts.startRecordingLabel, texts.pageTitle]) {
      expect(
        find.semantics.byPredicate(
          (node) => node.label == label && !node.flagsCollection.scopesRoute,
        ),
        findsOne,
        reason: label,
      );
    }
    handle.dispose();
    await app.stop(tester);
  });
}
