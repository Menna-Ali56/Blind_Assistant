import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/accessibility/semantics_extension.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/inference/scene_description_result.dart';
import '../../../../core/widgets/screen_with_actions.dart';
import '../../../camera/domain/entities/captured_image.dart';
import '../../../camera_capture/presentation/widgets/camera_action_button.dart';
import '../../scene_description_route.dart';
import '../cubit/scene_description_cubit.dart';
import '../texts/photo_question_texts_lookup.dart';
import '../texts/scene_description_texts.dart';

class SceneDoneView extends StatelessWidget {
  const SceneDoneView({
    super.key,
    required this.texts,
    required this.result,
    required this.image,
  });

  final SceneDescriptionTexts texts;
  final SceneDescriptionResult result;
  final CapturedImage image;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SceneDescriptionCubit>();
    final styles = Theme.of(context).textTheme;
    return ScreenWithActions(
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(result.description, style: styles.headlineSmall),
          if (result.detectedObjects.isNotEmpty) ...[
            const SizedBox(height: AppDimens.itemGap),
            Text(texts.objectsLabel, style: styles.titleMedium).asHeader(),
            const SizedBox(height: AppDimens.chipGap),
            Wrap(
              spacing: AppDimens.chipGap,
              runSpacing: AppDimens.chipGap,
              children: [
                for (final name in result.detectedObjects)
                  Chip(label: Text(name)),
              ],
            ),
          ],
        ],
      ),
      actions: [
        CameraActionButton(label: texts.describeAgain, onTap: cubit.describe),
        CameraActionButton(
          label: texts.repeat,
          onTap: cubit.repeat,
          primary: false,
        ),
        CameraActionButton(
          label: photoQuestionTextsFor(
            Localizations.localeOf(context).languageCode,
          ).openAction,
          onTap: () =>
              unawaited(context.push<void>(photoQuestionPath, extra: image)),
          primary: false,
        ),
      ],
    );
  }
}
