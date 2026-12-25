import 'package:get_it/get_it.dart';

import '../../core/di/cubit_registration.dart';
import '../../core/di/di_module.dart';
import '../../core/errors/supervisors/error_supervisor.dart';
import '../../core/inference/mobile_action.dart';
import '../../core/models/bundled/bundled_model_registry.dart';
import '../../core/models/model_ids.dart';
import '../../core/models/models_module.dart';
import '../../core/output/output.dart';
import '../../core/safety/safety.dart';
import '../camera_capture/domain/repositories/camera_session.dart';
import '../obstacle_warning/obstacle_warnings.dart';
import '../voice_assistant/vision_commands/feature_entries.dart';
import '../voice_assistant/vision_commands/vision_command_spec.dart';
import 'contracts/active_detection.dart';
import 'data/detector_model_file.dart';
import 'data/obstacle_detector.dart';
import 'data/ort_object_detector.dart';
import 'domain/repositories/object_detector.dart';
import 'domain/repositories/purpose_detectors.dart';
import 'object_detection_route.dart';
import 'presentation/cubit/live_detection_cubit.dart';
import 'presentation/detection_voice.dart';

class ObjectDetectionModule implements DiModule {
  const ObjectDetectionModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    final beforeRead = locator.isRegistered<BundledModelRegistry>()
        ? locator<BundledModelRegistry>().vision.ensureInstalled
        : null;
    locator
      ..registerLazySingleton<DetectorModelFile>(
        () => DetectorModelFile(
          beforeRead: beforeRead,
          updated: updatedModel(locator, ModelIds.objects),
        ),
      )
      ..registerLazySingleton<ObjectDetector>(
        () => OrtObjectDetector(modelFile: locator<DetectorModelFile>()),
        dispose: (detector) => detector.close(),
      )
      ..registerLazySingleton<ObjectDetector>(
        () => obstacleDetector(
          beforeRead: beforeRead,
          updated: updatedModel(locator, ModelIds.obstacles),
          objects: locator<ObjectDetector>(),
        ),
        instanceName: obstacleDetectorName,
        dispose: (detector) => detector.close(),
      )
      ..registerLazySingleton<ActiveDetection>(ActiveDetection.new)
      ..registerCubit<LiveDetectionCubit>(
        (l) => LiveDetectionCubit(
          session: l<CameraSession>(),
          detectors: PurposeDetectors(
            objects: l<ObjectDetector>(),
            obstacles: l<ObjectDetector>(instanceName: obstacleDetectorName),
          ),
          voice: DetectionVoice(
            output: l<OutputCoordinator>(),
            languageCode: languageCode,
          ),
          supervisor: l<ErrorSupervisor>(),
          watchdog: l.isRegistered<SafetyWatchdog>()
              ? l<SafetyWatchdog>()
              : null,
          screen: l.isRegistered<ScreenAwake>() ? l<ScreenAwake>() : null,
          obstacles: l.isRegistered<ObstacleWarnings>()
              ? l<ObstacleWarnings>()
              : null,
          active: l<ActiveDetection>(),
        ),
      );
    locator<FeatureEntries>()
      ..add(VisionCommandIds.whatInFront, liveDetectionPath)
      ..add(MobileAction.openCameraObstacle.code, obstacleWarningsPath);
  }
}
