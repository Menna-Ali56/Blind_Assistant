import 'package:go_router/go_router.dart';

import '../../core/di/injected_cubit.dart';
import '../camera/domain/entities/captured_image.dart';
import 'presentation/cubit/photo_question_cubit.dart';
import 'presentation/cubit/scene_description_cubit.dart';
import 'presentation/pages/photo_question_page.dart';
import 'presentation/pages/scene_description_page.dart';

const String sceneDescriptionPath = '/scene-description';
const String photoQuestionPath = '/photo-question';

GoRoute sceneDescriptionRoute() => GoRoute(
  path: sceneDescriptionPath,
  builder: (context, state) =>
      const InjectedCubit<SceneDescriptionCubit>(child: SceneDescriptionPage()),
);

/// Opened with the photo, without one it goes to the screen that takes it
GoRoute photoQuestionRoute() => GoRoute(
  path: photoQuestionPath,
  redirect: (context, state) =>
      state.extra is CapturedImage ? null : sceneDescriptionPath,
  builder: (context, state) => InjectedCubit<PhotoQuestionCubit>(
    child: PhotoQuestionPage(image: state.extra! as CapturedImage),
  ),
);
