import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/accessibility/semantics_extension.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/widgets/screen_with_actions.dart';
import '../../../camera_capture/presentation/widgets/camera_action_button.dart';
import '../cubit/scene_description_cubit.dart';
import '../texts/scene_description_texts.dart';

/// These views hold no live region because the voice already speaks each change
class SceneIdleView extends StatelessWidget {
  const SceneIdleView({super.key, required this.texts});

  final SceneDescriptionTexts texts;

  @override
  Widget build(BuildContext context) => ScreenWithActions(
    content: _SceneMessage(texts.idleHint),
    actions: [
      CameraActionButton(
        label: texts.describeButton,
        onTap: context.read<SceneDescriptionCubit>().describe,
      ),
    ],
  );
}

class SceneLoadingView extends StatelessWidget {
  const SceneLoadingView({super.key, required this.texts});

  final SceneDescriptionTexts texts;

  @override
  Widget build(BuildContext context) => ScreenWithActions(
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator().decorative(),
        const SizedBox(height: AppDimens.itemGap),
        _SceneMessage(texts.describing),
      ],
    ),
    actions: [
      CameraActionButton(
        label: texts.cancel,
        onTap: context.read<SceneDescriptionCubit>().cancel,
        primary: false,
      ),
    ],
  );
}

class SceneFailedView extends StatelessWidget {
  const SceneFailedView({
    super.key,
    required this.texts,
    required this.message,
  });

  final SceneDescriptionTexts texts;
  final String message;

  @override
  Widget build(BuildContext context) => ScreenWithActions(
    content: _SceneMessage(message),
    actions: [
      CameraActionButton(
        label: texts.retry,
        onTap: context.read<SceneDescriptionCubit>().describe,
      ),
    ],
  );
}

class _SceneMessage extends StatelessWidget {
  const _SceneMessage(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.titleLarge,
  );
}
