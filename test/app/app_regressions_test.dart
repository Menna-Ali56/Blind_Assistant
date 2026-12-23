import 'package:baseer/core/navigation/app_destination.dart';
import 'package:baseer/core/theme/app_text_theme.dart';
import 'package:baseer/features/camera_capture/presentation/widgets/camera_action_button.dart';
import 'package:baseer/features/home/domain/entities/home_quick_action.dart';
import 'package:baseer/features/home/presentation/texts/home_texts_lookup.dart';
import 'package:baseer/features/navigation/navigation_route.dart';
import 'package:baseer/features/object_detection/object_detection_route.dart';
import 'package:baseer/features/object_detection/presentation/texts/detection_texts_ar.dart';
import 'package:baseer/features/scene_description/scene_description_route.dart';
import 'package:baseer/features/settings/presentation/texts/server_address_texts_ar.dart';
import 'package:baseer/features/settings/presentation/widgets/settings_list.dart';
import 'package:baseer/features/settings/settings_route.dart';
import 'package:baseer/features/voice_assistant/presentation/texts/voice_assistant_texts_ar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

final RegExp _latin = RegExp('[A-Za-z]');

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
    expect(homeQuickActions.map((item) => item.card), HomeCard.values);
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
    ]) {
      await app.open(tester, path);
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
    expect(find.bySemanticsLabel(texts.startRecordingLabel), findsOneWidget);
    handle.dispose();
    await app.stop(tester);
  });

  testWidgets('a missing detection model offers a working retry', (
    tester,
  ) async {
    app.detector.ready = false;
    await app.start(tester);
    await app.open(tester, liveDetectionPath);
    expect(app.detector.loads, 1);

    app.detector.ready = true;
    await tester.tap(
      find.widgetWithText(CameraActionButton, arabicDetectionTexts.startAction),
    );
    await app.settle(tester);
    expect(app.detector.loads, 2);
    expect(app.detector.detects, greaterThan(0));
    await app.stop(tester);
  });

  testWidgets('the server field says its name once', (tester) async {
    final handle = tester.ensureSemantics();
    await app.start(tester);
    await app.open(tester, settingsPath);
    final label = arabicServerAddressTexts.fieldLabel;
    await tester.ensureVisible(find.byType(TextField, skipOffstage: false));
    await app.settle(tester);

    final spoken = tester.getSemantics(find.byType(EditableText)).label;
    expect(label.allMatches(spoken), hasLength(1), reason: spoken);
    handle.dispose();
    await app.stop(tester);
  });

  testWidgets('the settings title is small enough for big text', (
    tester,
  ) async {
    await app.start(tester);
    await app.open(tester, settingsPath);
    final header = tester.widget<Text>(
      find.descendant(
        of: find.byType(SettingsList),
        matching: find.text('الإعدادات'),
      ),
    );
    final limit = AppTextTheme.base.headlineMedium!.fontSize!;
    expect(header.style!.fontSize, lessThanOrEqualTo(limit));
    await app.stop(tester);
  });
}
