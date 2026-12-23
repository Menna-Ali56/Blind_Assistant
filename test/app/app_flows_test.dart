import 'package:baseer/core/di/injector.dart';
import 'package:baseer/core/inference/mobile_action.dart';
import 'package:baseer/features/camera_capture/presentation/pages/camera_capture_page.dart';
import 'package:baseer/features/home/domain/entities/home_quick_action.dart';
import 'package:baseer/features/scene_description/scene_description_route.dart';
import 'package:baseer/features/voice_assistant/detection_commands.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_registry.dart';
import 'package:baseer/features/voice_assistant/guidance_commands.dart';
import 'package:baseer/features/voice_assistant/ocr_commands.dart';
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
}
