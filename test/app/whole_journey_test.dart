import 'package:baseer/core/di/injector.dart';
import 'package:baseer/core/navigation/app_destination.dart';
import 'package:baseer/features/camera_capture/presentation/pages/camera_capture_page.dart';
import 'package:baseer/features/cane_disclaimer/presentation/texts/disclaimer_texts_ar.dart';
import 'package:baseer/features/consent/consent.dart';
import 'package:baseer/features/consent/presentation/texts/consent_texts_ar.dart';
import 'package:baseer/features/home/domain/entities/home_quick_action.dart';
import 'package:baseer/features/home/presentation/pages/home_page.dart';
import 'package:baseer/features/home/presentation/texts/home_texts_ar.dart';
import 'package:baseer/features/home/presentation/widgets/quick_action_card.dart';
import 'package:baseer/features/permissions/permissions.dart';
import 'package:baseer/features/permissions/presentation/texts/permission_texts_ar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/permissions/permission_test_support.dart';
import 'app_harness.dart';

/// These cards open a tab whose title is read by the screen reader
const Set<HomeCard> _tabs = {HomeCard.objects, HomeCard.readText};

/// Answers every question of the first launch and counts them
Future<int> _answerQuestions(
  WidgetTester tester,
  AppHarness app, {
  required bool allow,
}) async {
  final button = allow
      ? arabicPermissionTexts.allowAction
      : arabicPermissionTexts.notNowAction;
  var asked = 0;
  while (find.byType(HomePage).evaluate().isEmpty) {
    expect(find.text(button), findsOneWidget, reason: 'question $asked');
    await tester.tap(find.text(button));
    await app.settle(tester);
    asked++;
    expect(asked, lessThan(10), reason: 'the first launch never ends');
  }
  return asked;
}

void main() {
  for (final allow in [true, false]) {
    final answer = allow ? 'allowed' : 'refused';
    testWidgets('first launch to every feature and back, all $answer', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(411, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var closed = 0;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemNavigator.pop') closed++;
          return null;
        },
      );
      final access = FakePermissionRepository();
      if (!allow) access.requestResult = AccessStatus.denied;
      final app = AppHarness(firstLaunch: true, permissions: access);
      await app.start(tester);
      expect(arabicConsentTexts.allowAction, arabicPermissionTexts.allowAction);
      final asked = await _answerQuestions(tester, app, allow: allow);
      expect(asked, greaterThan(PermissionKind.askedAtStart.length));
      expect(sl<ConsentCubit>().state.record.granted.isNotEmpty, allow);

      final problems = <String>[];
      for (final card in shownHomeActions.map((item) => item.card)) {
        app.channel.spoken.clear();
        final title = arabicHomeTexts.card(card).title;
        final target = find.ancestor(
          of: find.text(title),
          matching: find.byType(QuickActionCard),
        );
        await tester.ensureVisible(target);
        await tester.tap(target);
        await app.settle(tester);
        final accept = find.text(arabicDisclaimerTexts.acceptAction);
        if (accept.evaluate().isNotEmpty) {
          await tester.ensureVisible(accept);
          await tester.tap(accept);
          await app.settle(tester);
        }
        if (find.byType(HomePage).evaluate().isNotEmpty) {
          problems.add('${card.name} did not open');
        }
        if (!_tabs.contains(card) && app.channel.spoken.isEmpty) {
          problems.add('${card.name} is silent');
        }
        final error = tester.takeException();
        if (error != null) problems.add('${card.name} $error');
        // one back closes the camera and one closes the screen behind it
        for (var i = 0; i < 2; i++) {
          if (find.byType(HomePage).evaluate().isNotEmpty) break;
          await tester.binding.handlePopRoute();
          await app.settle(tester);
        }
        if (find.byType(HomePage).evaluate().isEmpty) {
          problems.add('${card.name} back does not lead home');
          await app.open(tester, AppDestination.initial.path);
        }
        if (closed > 0) problems.add('${card.name} back closed the app');
        closed = 0;
        if (find.byType(CameraCapturePage).evaluate().isNotEmpty) {
          problems.add('${card.name} left the camera open');
        }
      }
      await tester.binding.handlePopRoute();
      expect(closed, 1, reason: 'back on the home screen leaves the app');
      await app.stop(tester);
      expect(problems, isEmpty);
    });
  }
}
