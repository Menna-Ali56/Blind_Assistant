import 'package:get_it/get_it.dart';

import '../../core/di/cubit_registration.dart';
import '../../core/di/di_module.dart';
import '../../core/errors/supervisors/error_supervisor.dart';
import '../../core/output/output.dart';
import '../camera_capture/domain/repositories/camera_session.dart';
import '../../core/inference/mobile_action.dart';
import '../voice_assistant/vision_commands/feature_entries.dart';
import '../voice_assistant/vision_commands/vision_command_spec.dart';
import 'data/detector_model_file.dart';
import 'data/ort_object_detector.dart';
import 'domain/repositories/object_detector.dart';
import 'object_detection_route.dart';
import 'presentation/cubit/live_detection_cubit.dart';
import 'presentation/detection_voice.dart';

class ObjectDetectionModule implements DiModule {
  const ObjectDetectionModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    locator
      ..registerLazySingleton<DetectorModelFile>(DetectorModelFile.new)
      ..registerLazySingleton<ObjectDetector>(
        () => OrtObjectDetector(modelFile: locator<DetectorModelFile>()),
        dispose: (detector) => detector.close(),
      )
      ..registerCubit<LiveDetectionCubit>(
        (l) => LiveDetectionCubit(
          session: l<CameraSession>(),
          detector: l<ObjectDetector>(),
          voice: DetectionVoice(
            output: l<OutputCoordinator>(),
            languageCode: languageCode,
          ),
          supervisor: l<ErrorSupervisor>(),
        ),
      );
    locator<FeatureEntries>()
      ..add(VisionCommandIds.whatInFront, liveDetectionPath)
      ..add(MobileAction.openCameraObstacle.code, liveDetectionPath);
  }
}
