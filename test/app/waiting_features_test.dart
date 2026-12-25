import 'dart:async';

import 'package:baseer/core/di/injector.dart';
import 'package:baseer/core/safety/safety.dart';
import 'package:baseer/features/camera/domain/entities/captured_image.dart';
import 'package:baseer/features/scene_description/presentation/pages/photo_question_page.dart';
import 'package:baseer/features/scene_description/scene_description_route.dart';
import 'package:baseer/features/walking_route/presentation/walking_route_page.dart';
import 'package:baseer/features/walking_route/walking_route_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

void main() {
  final photo = CapturedImage(bytes: Uint8List(1), capturedAt: DateTime(2026));

  for (final (path, extra, page) in <(String, Object?, Type)>[
    (walkingRoutePath, null, WalkingRoutePage),
    (photoQuestionPath, photo, PhotoQuestionPage),
  ]) {
    testWidgets('$path says it is not available on every visit', (
      tester,
    ) async {
      final app = AppHarness();
      await app.start(tester);
      sl<SafeStateGuard>().start();
      for (var visit = 0; visit < 5; visit++) {
        await app.open(tester, '/home');
        final before = app.channel.spoken.length;
        await app.open(tester, path, extra: extra);
        expect(find.byType(page), findsOneWidget, reason: 'visit $visit');
        expect(app.channel.spoken.length, before + 1, reason: 'visit $visit');
      }
      unawaited(sl<SafeStateGuard>().stop());
      await app.stop(tester);
    });
  }

  testWidgets('a photo question without a photo opens the camera screen', (
    tester,
  ) async {
    final app = AppHarness();
    await app.start(tester);
    await app.open(tester, photoQuestionPath);
    expect(find.byType(PhotoQuestionPage), findsNothing);
    await app.stop(tester);
  });
}
