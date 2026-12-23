import 'dart:async';
import 'dart:typed_data';

import 'package:baseer/core/errors/supervisors/error_supervisor.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/safety/safety.dart';
import 'package:baseer/features/cane_disclaimer/domain/repositories/mobility_gate.dart';
import 'package:baseer/features/object_detection/domain/repositories/purpose_detectors.dart';
import 'package:baseer/features/object_detection/object_detection.dart';
import 'package:baseer/features/object_detection/presentation/detection_voice.dart';
import 'package:baseer/features/obstacle_warning/data/obstacle_settings.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/pick_warning.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/rate_obstacle.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/warning_filter.dart';
import 'package:baseer/features/obstacle_warning/obstacle_warnings.dart';
import 'package:baseer/features/obstacle_warning/presentation/obstacle_voice.dart';

import '../camera_capture/camera_test_support.dart';
import '../permissions/permission_test_support.dart';
import 'detection_test_support.dart';

/// A detector that can hang after it answered, like a stuck model
class HangingDetector extends FakeDetector {
  Completer<void>? hang;

  @override
  Future<List<DetectedObject>> detect(Uint8List photo) async {
    final found = await super.detect(photo);
    await hang?.future;
    return found;
  }
}

class FakeGate implements MobilityGate {
  FakeGate({this.isOpen = true});

  @override
  final bool isOpen;

  @override
  Future<bool> check() async => isOpen;
}

class SpyObstacles extends ObstacleWarnings {
  SpyObstacles({required super.gate, required OutputCoordinator output})
    : super(
        pick: const PickWarning(RateObstacle(ObstacleSettings.rules)),
        filter: WarningFilter(
          confirmFrames: ObstacleSettings.confirmFrames,
          dangerConfirmFrames: ObstacleSettings.dangerConfirmFrames,
          repeatAfter: ObstacleSettings.repeatAfter,
          clearFrames: ObstacleSettings.clearFrames,
        ),
        voice: ObstacleVoice(output: output, languageCode: () => 'en'),
      );

  final List<List<DetectedObject>> frames = [];
  int stops = 0;

  @override
  void onFrame(List<DetectedObject> found) {
    frames.add(found);
    super.onFrame(found);
  }

  @override
  void stop() {
    stops++;
    super.stop();
  }
}

class ControlHarness {
  ControlHarness({
    ErrorSupervisor? supervisor,
    this.watchdog,
    ActiveDetection? active,
    bool obstacles = false,
    bool gateOpen = true,
    OutputCoordinator? output,
    Duration pause = Duration.zero,
    ScreenAwake? screen,
    ObjectDetector? obstacleDetector,
  }) : supervisor = supervisor ?? ErrorSupervisor() {
    spy = obstacles
        ? SpyObstacles(
            gate: FakeGate(isOpen: gateOpen),
            output: output ?? OutputCoordinator(channel),
          )
        : null;
    cubit = LiveDetectionCubit(
      session: session,
      screen: screen,
      detectors: PurposeDetectors(
        objects: detector,
        obstacles: obstacleDetector ?? detector,
      ),
      voice: DetectionVoice(
        output: output ?? OutputCoordinator(channel),
        languageCode: () => 'en',
      ),
      supervisor: this.supervisor,
      watchdog: watchdog,
      obstacles: spy,
      active: active,
      pause: pause,
    );
  }

  final ErrorSupervisor supervisor;
  final SafetyWatchdog? watchdog;
  final FakeCameraSession session = FakeCameraSession();
  final HangingDetector detector = HangingDetector();
  final RecordingChannel channel = RecordingChannel();
  late final SpyObstacles? spy;
  late final LiveDetectionCubit cubit;
}
