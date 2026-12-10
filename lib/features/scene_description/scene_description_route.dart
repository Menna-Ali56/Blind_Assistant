import 'package:go_router/go_router.dart';

import '../../core/di/injected_cubit.dart';
import 'presentation/cubit/scene_description_cubit.dart';
import 'presentation/pages/scene_description_page.dart';

const String sceneDescriptionPath = '/scene-description';

GoRoute sceneDescriptionRoute() => GoRoute(
  path: sceneDescriptionPath,
  builder: (context, state) =>
      const InjectedCubit<SceneDescriptionCubit>(child: SceneDescriptionPage()),
);
