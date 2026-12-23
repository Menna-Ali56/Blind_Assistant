import 'dart:async';

import 'package:baseer/core/di/injector.dart';
import 'package:baseer/core/inference/mobile_action.dart';
import 'package:baseer/features/cane_disclaimer/presentation/pages/cane_disclaimer_page.dart';
import 'package:baseer/features/cane_disclaimer/presentation/texts/disclaimer_texts_ar.dart';
import 'package:baseer/features/object_detection/object_detection_route.dart';
import 'package:baseer/features/home/presentation/pages/home_page.dart';
import 'package:baseer/features/object_detection/presentation/texts/detection_texts_ar.dart';
import 'package:baseer/features/voice_assistant/vision_commands/feature_entries.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/object_detection/control_test_support.dart' show FakeGate;
import '../features/obstacle_warning/obstacle_test_support.dart' as warnings;
import 'app_harness.dart';

const _texts = arabicDetectionTexts;

void main() {
  testWidgets('the obstacle card has its own title and says warnings are on', (
    tester,
  ) async {
    final app = AppHarness();
    await app.start(tester);
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await app.settle(tester);

    await tester.tap(find.byIcon(Icons.route_outlined));
    await app.settle(tester);
    expect(find.text(_texts.obstaclesTitle), findsOneWidget);
    expect(find.textContaining(_texts.warningsOn), findsOneWidget);
    expect(app.channel.spoken, contains(_texts.warningsOn));

    // a paused screen warns about nothing and must not say that it does
    await tester.tap(find.text(_texts.pauseAction));
    await app.settle(tester);
    expect(find.textContaining(_texts.warningsOn), findsNothing);
    await app.stop(tester);
  });

  testWidgets('the objects screen keeps its own title', (tester) async {
    final app = AppHarness();
    await app.start(tester);
    await app.open(tester, liveDetectionPath);
    expect(find.text(_texts.title), findsOneWidget);
    expect(find.textContaining(_texts.warningsOn), findsNothing);
    await app.stop(tester);
  });

  testWidgets('the obstacle screen waits for the cane notice', (tester) async {
    final app = AppHarness(gate: FakeGate(isOpen: false));
    await app.start(tester);
    await app.open(tester, obstacleWarningsPath);
    expect(find.byType(CaneDisclaimerPage), findsOneWidget);
    expect(app.detector.detects, 0);
    await app.stop(tester);
  });

  testWidgets('back after the first cane notice goes home', (tester) async {
    final gate = warnings.FakeGate(isOpen: false);
    final app = AppHarness(gate: gate);
    await app.start(tester);
    unawaited(app.router.push<void>(obstacleWarningsPath));
    await app.settle(tester);
    gate.isOpen = true;
    await tester.tap(find.text(arabicDisclaimerTexts.acceptAction));
    await app.settle(tester);
    expect(find.text(_texts.obstaclesTitle), findsOneWidget);
    expect(app.router.canPop(), isTrue);
    app.router.pop();
    await app.settle(tester);
    expect(find.byType(HomePage), findsOneWidget);
    await app.stop(tester);
  });

  testWidgets('the voice command opens the obstacle screen', (tester) async {
    final app = AppHarness();
    await app.start(tester);
    expect(
      sl<FeatureEntries>().pathFor(MobileAction.openCameraObstacle.code),
      obstacleWarningsPath,
    );
    await app.stop(tester);
  });
}
