import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/errors/messages/error_message_mapper.dart';
import '../../../../core/widgets/screen_scaffold.dart';
import '../cubit/scene_description_cubit.dart';
import '../cubit/scene_description_state.dart';
import '../texts/scene_description_texts_lookup.dart';
import '../widgets/scene_done_view.dart';
import '../widgets/scene_status_views.dart';

class SceneDescriptionPage extends StatefulWidget {
  const SceneDescriptionPage({super.key, this.autoStart = true});

  /// Opens the camera as soon as the screen shows
  final bool autoStart;

  @override
  State<SceneDescriptionPage> createState() => _SceneDescriptionPageState();
}

class _SceneDescriptionPageState extends State<SceneDescriptionPage> {
  @override
  void initState() {
    super.initState();
    if (!widget.autoStart) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<SceneDescriptionCubit>().describe();
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final texts = sceneDescriptionTextsFor(lang);
    return ScreenScaffold(
      title: texts.title,
      child: Padding(
        padding: AppDimens.pagePadding,
        child: BlocBuilder<SceneDescriptionCubit, SceneDescriptionState>(
          builder: (context, state) => switch (state.stage) {
            SceneStage.idle => SceneIdleView(texts: texts),
            SceneStage.capturing ||
            SceneStage.describing => SceneLoadingView(texts: texts),
            SceneStage.done => SceneDoneView(
              texts: texts,
              result: state.result!,
              image: state.image!,
            ),
            SceneStage.failed => SceneFailedView(
              texts: texts,
              message: const ErrorMessageMapper().map(
                state.failure!,
                languageCode: lang,
              ),
            ),
          },
        ),
      ),
    );
  }
}
