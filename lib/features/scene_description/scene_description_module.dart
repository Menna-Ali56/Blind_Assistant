import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/cubit_registration.dart';
import '../../core/di/di_module.dart';
import '../../core/errors/failures/failure.dart';
import '../../core/errors/supervisors/error_supervisor.dart';
import '../../core/execution/execution.dart';
import '../../core/execution/feature_switches.dart';
import '../../core/inference/mobile_action.dart';
import '../../core/output/output.dart';
import '../camera_capture/domain/entities/camera_subject.dart';
import '../ocr/flow/route_image_source.dart';
import '../vision/data/processors/vision_cloud_runner.dart';
import '../vision/data/processors/vision_processors.dart';
import '../vision/data/remote/vision_api.dart';
import '../voice_assistant/vision_commands/feature_entries.dart';
import 'contracts/photo_questions.dart';
import 'contracts/scene_describer.dart';
import 'data/cloud_photo_questions.dart';
import 'data/cloud_scene_describer.dart';
import 'data/waiting_photo_questions.dart';
import 'presentation/cubit/photo_question_cubit.dart';
import 'presentation/cubit/scene_description_cubit.dart';
import 'presentation/photo_question_voice.dart';
import 'presentation/scene_description_voice.dart';
import 'scene_description_route.dart';

// register this after VisionCommandsModule because it adds its screen there
class SceneDescriptionModule implements DiModule {
  const SceneDescriptionModule({
    this.languageCode = defaultLanguageCode,
    this.photoQuestions = FeatureSwitches.photoQuestions,
  });

  final String Function() languageCode;
  final bool photoQuestions;

  /// A missing camera permission is left to the camera screen to ask for
  static Failure? _blockedBy(ExecutionRouter router) =>
      switch (router.route(ExecutionFeature.sceneDescription)) {
        Unavailable(reason: UnavailableReason.permissionMissing) => null,
        final Unavailable decision => decision.toFailure(),
        _ => null,
      };

  void _registerQuestions(GetIt locator) {
    if (!locator.isRegistered<PhotoQuestions>()) {
      locator.registerLazySingleton<PhotoQuestions>(
        () => photoQuestions
            ? CloudPhotoQuestions(
                runner: locator<VisionCloudRunner>(),
                api: locator<VisionApi>(),
                languageCode: languageCode,
              )
            : const WaitingPhotoQuestions(),
      );
    }
    locator.registerCubit<PhotoQuestionCubit>(
      (l) => PhotoQuestionCubit(
        questions: l<PhotoQuestions>(),
        voice: PhotoQuestionVoice(
          output: l<OutputCoordinator>(),
          languageCode: languageCode,
        ),
        supervisor: l<ErrorSupervisor>(),
      ),
    );
  }

  @override
  void register(GetIt locator) {
    if (!locator.isRegistered<SceneDescriber>()) {
      locator.registerLazySingleton<SceneDescriber>(
        () => CloudSceneDescriber(locator<DescribeCloudProcessor>()),
      );
    }
    _registerQuestions(locator);
    locator.registerCubit<SceneDescriptionCubit>(
      (l) => SceneDescriptionCubit(
        source: RouteImageSource(
          () => l<GoRouter>(),
          subject: CameraSubject.scene,
        ),
        describer: l<SceneDescriber>(),
        voice: SceneDescriptionVoice(
          output: l<OutputCoordinator>(),
          languageCode: languageCode,
        ),
        supervisor: l<ErrorSupervisor>(),
        blockedBy: () => _blockedBy(l<ExecutionRouter>()),
      ),
    );
    locator<FeatureEntries>().add(
      MobileAction.openCameraDescribe.code,
      sceneDescriptionPath,
    );
  }
}
