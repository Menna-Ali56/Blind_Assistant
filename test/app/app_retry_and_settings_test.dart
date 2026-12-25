import 'package:baseer/core/theme/app_text_theme.dart';
import 'package:baseer/features/camera_capture/presentation/widgets/camera_action_button.dart';
import 'package:baseer/features/object_detection/object_detection_route.dart';
import 'package:baseer/features/object_detection/presentation/texts/detection_texts_ar.dart';
import 'package:baseer/features/settings/presentation/texts/server_address_texts_ar.dart';
import 'package:baseer/features/settings/presentation/widgets/settings_list.dart';
import 'package:baseer/features/settings/settings_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'screen_checks.dart';

void main() {
  late AppHarness app;
  setUp(() => app = AppHarness());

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

  testWidgets('the example server address is never cut', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await app.start(tester);
    await app.open(tester, settingsPath);
    await tester.enterText(find.byType(TextField, skipOffstage: false), '');
    await app.settle(tester);

    expect(find.text(arabicServerAddressTexts.fieldHint), findsOneWidget);
    expect(cutTexts(tester), isEmpty);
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
