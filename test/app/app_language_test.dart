import 'dart:io';

import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/di/injector.dart';
import 'package:baseer/core/navigation/app_destination.dart';
import 'package:baseer/features/camera_capture/camera_capture.dart';
import 'package:baseer/features/cane_disclaimer/cane_disclaimer.dart';
import 'package:baseer/features/consent/consent.dart';
import 'package:baseer/features/navigation/navigation_route.dart';
import 'package:baseer/features/object_detection/object_detection_route.dart';
import 'package:baseer/features/permissions/permissions.dart';
import 'package:baseer/features/qr_scanner/qr_scanner_route.dart';
import 'package:baseer/features/scene_description/scene_description_route.dart';
import 'package:baseer/features/settings/domain/repositories/settings_repository.dart';
import 'package:baseer/features/settings/settings_route.dart';
import 'package:baseer/features/voice_assistant/data/local_voice_settings.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/local_intent_classifier.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/voice_intents_classifier.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/voice_intents_loader.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_registry.dart';
import 'package:baseer/features/voice_assistant/session_commands/session_command_ids.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

final RegExp _arabic = RegExp('[\u0600-\u06FF]');
const String _arabicName = 'العربية';

final List<String> _screens = [
  for (final item in AppDestination.values) item.path,
  settingsPath,
  cameraCapturePath,
  liveDetectionPath,
  obstacleWarningsPath,
  sceneDescriptionPath,
  navigationPath,
  qrScannerPath,
  DisclaimerSettings.path,
  permissionsPath,
  consentPath,
];

Set<String> _shown(WidgetTester tester) => {
  for (final text in tester.widgetList<Text>(find.byType(Text)))
    text.data ?? text.textSpan?.toPlainText() ?? '',
};

void main() {
  late AppHarness app;
  setUp(() => app = AppHarness());

  Future<void> tapLanguage(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await app.open(tester, settingsPath);
    await tester.tap(find.byIcon(Icons.language));
    await app.settle(tester);
  }

  testWidgets('switching the language changes the screens and the speech', (
    tester,
  ) async {
    await app.start(tester);
    expect(find.text('الرئيسية'), findsOneWidget);
    app.channel.spoken.clear();

    await tapLanguage(tester);
    expect(find.text('Settings'), findsOneWidget);
    expect(app.channel.spoken.last, 'Language, English');
    expect(app.channel.languages.last, AppLanguages.english);

    final left = <String>[];
    for (final path in _screens) {
      await app.open(tester, path);
      left.addAll([
        for (final text in _shown(tester))
          if (text != _arabicName && _arabic.hasMatch(text)) '$path $text',
      ]);
    }
    expect(left, isEmpty);
    expect(app.channel.spoken.length, greaterThan(3));
    expect(app.channel.spoken.where(_arabic.hasMatch), isEmpty);
    expect(app.channel.languages.toSet(), {AppLanguages.english});

    final help = sl<CommandRegistry>().find(SessionCommandIds.help)!;
    expect((await help.run(const {})).spoken, isNot(contains(_arabic)));

    await tapLanguage(tester);
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(app.channel.spoken.last, 'اللغة، $_arabicName');
    expect(app.channel.languages.last, AppLanguages.arabic);
    await app.open(tester, AppDestination.home.path);
    final bar = tester.element(find.byType(NavigationBar));
    expect(Directionality.of(bar), TextDirection.rtl);
    await app.stop(tester);
  });

  testWidgets('a screen that stays open changes too', (tester) async {
    await app.start(tester);
    await app.open(tester, AppDestination.assistant.path);
    await tapLanguage(tester);
    await app.open(tester, AppDestination.assistant.path);
    expect(_shown(tester).where(_arabic.hasMatch), isEmpty);
    await app.stop(tester);
  });

  testWidgets('the language is saved', (tester) async {
    await app.start(tester);
    await tapLanguage(tester);
    final saved = await sl<SettingsRepository>().load();
    saved.fold(
      onSuccess: (s) => expect(s.language, AppLanguage.english),
      onFailure: (failure) => fail('$failure'),
    );
    await app.stop(tester);
  });

  testWidgets('the language changes by voice in both languages', (
    tester,
  ) async {
    await app.start(tester);
    final classifier = VoiceIntentsClassifier(
      engine: voiceIntentEngineFrom(
        File(LocalVoiceSettings.intentModelAsset).readAsStringSync(),
      ),
    );
    for (final (words, reply) in const [
      ('اتكلم إنجليزي', 'Language is now English.'),
      ('speak english', 'Language is now English.'),
      ('speak arabic', 'اللغة الآن $_arabicName.'),
      ('غير اللغة', 'Language is now English.'),
    ]) {
      final match = classifier.classify(words);
      expect(match.action, IntentAction.execute, reason: words);
      final command = sl<CommandRegistry>().find(match.entry!.id)!;
      expect((await command.run(match.entry!.slots)).spoken, reply);
    }
    await app.stop(tester);
  });
}
