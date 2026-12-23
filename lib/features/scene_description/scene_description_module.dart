import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/cubit_registration.dart';
import '../../core/di/di_module.dart';
import '../../core/errors/failures/failure.dart';
import '../../core/errors/supervisors/error_supervisor.dart';
import '../../core/execution/execution.dart';
import '../../core/inference/mobile_action.dart';
import '../../core/output/output.dart';
import '../camera_capture/domain/entities/camera_subject.dart';
import '../ocr/flow/route_image_source.dart';
import '../vision/data/processors/vision_processors.dart';
import '../voice_assistant/vision_commands/feature_entries.dart';
import 'contracts/scene_describer.dart';
import 'data/cloud_scene_describer.dart';
import 'data/demo_scene_describer.dart';
import 'presentation/cubit/scene_description_cubit.dart';
import 'presentation/scene_description_voice.dart';
import 'scene_description_route.dart';

// register this after VisionCommandsModule because it adds its screen there
// use --dart-define=SCENE_DEMO=true only for local ui testing,
// a release build ignores it
class SceneDescriptionModule implements DiModule {
  const SceneDescriptionModule({
    this.languageCode = defaultLanguageCode,
    this.demo = _demoDefault,
  });

  static const bool _demoDefault =
      !kReleaseMode && bool.fromEnvironment('SCENE_DEMO');

  final String Function() languageCode;
  final bool demo;

  /// A missing camera permission is left to the camera screen to ask for
  static Failure? _blockedBy(ExecutionRouter router) =>
      switch (router.route(ExecutionFeature.sceneDescription)) {
        Unavailable(reason: UnavailableReason.permissionMissing) => null,
        final Unavailable decision => decision.toFailure(),
        _ => null,
      };

  @override
  void register(GetIt locator) {
    if (!locator.isRegistered<SceneDescriber>()) {
      locator.registerLazySingleton<SceneDescriber>(
        () => demo
            ? DemoSceneDescriber(languageCode: languageCode)
            : CloudSceneDescriber(locator<DescribeCloudProcessor>()),
      );
    }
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
        blockedBy: demo ? () => null : () => _blockedBy(l<ExecutionRouter>()),
      ),
    );
    locator<FeatureEntries>().add(
      MobileAction.openCameraDescribe.code,
      sceneDescriptionPath,
    );
  }
}
