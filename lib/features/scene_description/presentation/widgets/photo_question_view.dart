import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/accessibility/semantics_extension.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/errors/failures/not_ready_failure.dart';
import '../../../../core/errors/messages/error_message_mapper.dart';
import '../../../../core/widgets/screen_with_actions.dart';
import '../../../camera_capture/presentation/widgets/camera_action_button.dart';
import '../cubit/photo_question_cubit.dart';
import '../cubit/photo_question_state.dart';
import '../texts/photo_question_texts.dart';

/// The voice speaks each change so nothing here is a live region
class PhotoQuestionView extends StatelessWidget {
  const PhotoQuestionView({
    super.key,
    required this.texts,
    required this.state,
    required this.question,
    required this.languageCode,
  });

  final PhotoQuestionTexts texts;
  final PhotoQuestionState state;
  final TextEditingController question;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PhotoQuestionCubit>();
    final styles = Theme.of(context).textTheme;
    final failure = state.failure;
    final answer = state.answer;
    Widget message(String text) =>
        Text(text, textAlign: TextAlign.center, style: styles.titleLarge);
    String problem() =>
        const ErrorMessageMapper().map(failure!, languageCode: languageCode);

    if (failure is NotReadyFailure) {
      return Center(child: SingleChildScrollView(child: message(problem())));
    }
    if (state.stage == QuestionStage.asking) {
      return ScreenWithActions(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator().decorative(),
            const SizedBox(height: AppDimens.itemGap),
            message(texts.asking),
          ],
        ),
        actions: [
          CameraActionButton(
            label: texts.cancel,
            onTap: cubit.cancel,
            primary: false,
          ),
        ],
      );
    }
    return ScreenWithActions(
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (failure != null)
            message(problem())
          else if (answer != null)
            message(texts.spoken(answer))
          else
            message(texts.hint),
          const SizedBox(height: AppDimens.itemGap),
          Semantics(
            label: texts.fieldLabel,
            child: TextField(
              controller: question,
              textInputAction: TextInputAction.send,
              onSubmitted: cubit.ask,
              decoration: InputDecoration(
                hintText: texts.fieldLabel,
                hintMaxLines: AppDimens.hintLines,
              ),
            ),
          ),
        ],
      ),
      actions: [
        CameraActionButton(
          label: texts.askAction,
          onTap: () => cubit.ask(question.text),
        ),
        if (answer != null)
          CameraActionButton(
            label: texts.repeat,
            onTap: cubit.repeat,
            primary: false,
          ),
      ],
    );
  }
}
