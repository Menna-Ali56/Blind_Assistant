import 'dart:async'; // TEMP
import 'dart:typed_data'; // TEMP

import 'package:get_it/get_it.dart';

import '../../core/di/cubit_registration.dart';
import '../../core/di/di_module.dart';
import '../../core/errors/supervisors/error_supervisor.dart';
import '../../core/output/output.dart';
import '../camera/domain/entities/camera_frame.dart'; // TEMP
import '../camera_capture/domain/repositories/camera_session.dart';
import '../../core/inference/mobile_action.dart';
import '../voice_assistant/vision_commands/feature_entries.dart';
import '../voice_assistant/vision_commands/vision_command_spec.dart';
import '../../core/safety/safety_watchdog.dart';
import '../obstacle_warning/obstacle_warnings.dart';
import 'contracts/active_detection.dart';
import 'data/detector_model_file.dart';
import 'data/ort_object_detector.dart'; // ignore: unused_import
import 'domain/entities/detected_object.dart'; // TEMP
import 'domain/repositories/object_detector.dart';
import 'object_detection_route.dart';
import 'presentation/cubit/live_detection_cubit.dart';
import 'presentation/detection_voice.dart';

// TEMP:
// 0 = never hang, 3 = hang after 3 frames (tests the watchdog)
const _hangAfter = 3;

// TEMP
class _FakeDetector implements ObjectDetector {
  int _frames = 0;

  @override
  Future<bool> load() async => true;

  @override
  Future<List<DetectedObject>> detectFrame(CameraFrame frame) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (_hangAfter > 0 && ++_frames > _hangAfter) {
      await Completer<void>().future; // never completes = a stall
    }
    return const [
      DetectedObject(
        labelId: 0,
        score: 0.9,
        left: 0.3,
        top: 0.3,
        right: 0.6,
        bottom: 0.8,
      ),
    ];
  }

  @override
  Future<List<DetectedObject>> detect(Uint8List photo) async => [];

  @override
  Future<void> close() async {}
}

class ObjectDetectionModule implements DiModule {
  const ObjectDetectionModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    locator
      ..registerLazySingleton<DetectorModelFile>(DetectorModelFile.new)
      ..registerLazySingleton<ObjectDetector>(
        // TEMP: was OrtObjectDetector(modelFile: locator<DetectorModelFile>())
        _FakeDetector.new,
        dispose: (detector) => detector.close(),
      )
      ..registerLazySingleton<ActiveDetection>(ActiveDetection.new)
      ..registerCubit<LiveDetectionCubit>(
        (l) => LiveDetectionCubit(
          session: l<CameraSession>(),
          detector: l<ObjectDetector>(),
          voice: DetectionVoice(
            output: l<OutputCoordinator>(),
            languageCode: languageCode,
          ),
          supervisor: l<ErrorSupervisor>(),
          watchdog: l.isRegistered<SafetyWatchdog>()
              ? l<SafetyWatchdog>()
              : null,
          obstacles: l.isRegistered<ObstacleWarnings>()
              ? l<ObstacleWarnings>()
              : null,
          active: l<ActiveDetection>(),
        ),
      );
    locator<FeatureEntries>()
      ..add(VisionCommandIds.whatInFront, liveDetectionPath)
      ..add(MobileAction.openCameraObstacle.code, liveDetectionPath);
  }
}
