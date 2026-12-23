import 'dart:async';

import 'package:baseer/core/di/injector.dart';
import 'package:baseer/core/inference/mobile_action.dart';
import 'package:baseer/core/navigation/app_destination.dart';
import 'package:baseer/features/camera_capture/domain/entities/camera_subject.dart';
import 'package:baseer/features/camera_capture/presentation/pages/camera_capture_page.dart';
import 'package:baseer/features/camera_capture/presentation/texts/camera_texts_ar.dart';
import 'package:baseer/features/currency/flow/currency_flow.dart';
import 'package:baseer/features/home/domain/entities/home_quick_action.dart';
import 'package:baseer/features/ocr/flow/ocr_flow.dart';
import 'package:baseer/features/permissions/domain/repositories/permission_repository.dart';
import 'package:baseer/features/permissions/permissions.dart';
import 'package:baseer/features/permissions/presentation/texts/permission_texts_ar.dart';
import 'package:baseer/features/scene_description/scene_description_route.dart';
import 'package:baseer/features/voice_assistant/detection_commands.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_registry.dart';
import 'package:baseer/features/voice_assistant/guidance_commands.dart';
import 'package:baseer/features/voice_assistant/ocr_commands.dart';
import 'package:baseer/features/voice_assistant/presentation/texts/voice_assistant_texts_ar.dart';
import 'package:baseer/features/voice_assistant/presentation/widgets/assistant_mic_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

void main() {
  testWidgets('every feature on the home screen opens by voice', (
    tester,
  ) async {
    final app = AppHarness();
    await app.start(tester);
    final registry = sl<CommandRegistry>();
    final ids = {
      HomeCard.objects: DetectionCommandIds.start,
      HomeCard.readText: OcrCommandIds.read,
      HomeCard.money: MobileAction.openCameraCurrency.code,
      HomeCard.scene: MobileAction.openCameraDescribe.code,
      HomeCard.safeWalk: MobileAction.openCameraObstacle.code,
      HomeCard.indoor: GuidanceCommandIds.start,
      HomeCard.walkTo: GuidanceCommandIds.walk,
    };
    expect(ids.keys, HomeCard.values);
    for (final id in ids.values) {
      expect(registry.find(id), isNotNull, reason: id);
    }
    await app.stop(tester);
  });

  testWidgets('describe scene offline tells the user and opens no camera', (
    tester,
  ) async {
    final app = AppHarness();
    await app.start(tester);
    await app.open(tester, sceneDescriptionPath);
    expect(find.byType(CameraCapturePage), findsNothing);
    expect(app.channel.spoken, isNotEmpty);
    await app.stop(tester);
  });

  testWidgets('a device without the phone plugins shows a clear message', (
    tester,
  ) async {
    final app = AppHarness(permissions: const NoPlatformPermissions());
    await app.start(tester);

    // the first launch asks for permissions and must not stop here
    await tester.tap(find.text(arabicPermissionTexts.allowAction));
    await app.settle(tester);
    expect(find.text(arabicPermissionTexts.failedMessage), findsOneWidget);
    expect(app.channel.spoken, contains(arabicPermissionTexts.failedMessage));
    for (var i = 0; i < PermissionKind.askedAtStart.length; i++) {
      await tester.tap(find.text(arabicPermissionTexts.notNowAction));
      await app.settle(tester);
    }
    expect(find.byType(NavigationBar), findsOneWidget);

    await app.open(tester, AppDestination.assistant.path);
    await tester.tap(find.byType(AssistantMicButton));
    await app.settle(tester);
    expect(
      find.text(arabicVoiceAssistantTexts.microphoneUnavailable),
      findsOneWidget,
    );
    await app.stop(tester);
  });

  testWidgets('each feature gives its own camera hint', (tester) async {
    final app = AppHarness();
    await app.start(tester);
    for (final (subject, start) in <(CameraSubject, Future<void> Function())>[
      (CameraSubject.text, () => sl<OcrFlow>().start()),
      (CameraSubject.currency, () => sl<CurrencyFlow>().start()),
    ]) {
      unawaited(start());
      await app.settle(tester);
      expect(app.channel.spoken, contains(arabicCameraTexts.ready[subject]));
      app.router.pop();
      await app.settle(tester);
    }
    expect(arabicCameraTexts.ready.keys, CameraSubject.values);
    expect(arabicCameraTexts.ready.values.toSet(), hasLength(3));
    await app.stop(tester);
  });
}

/// Behaves like a platform that has no permission plugin
class NoPlatformPermissions implements PermissionRepository {
  const NoPlatformPermissions();

  Never _missing() => throw MissingPluginException();

  @override
  Future<AccessStatus> statusOf(PermissionKind kind) async => _missing();

  @override
  Future<Map<PermissionKind, AccessStatus>> statuses() async => _missing();

  @override
  Future<AccessStatus> request(PermissionKind kind) async => _missing();

  @override
  Future<bool> openSettings() async => _missing();
}
