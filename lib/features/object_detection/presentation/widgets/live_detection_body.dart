import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/accessibility/semantics_extension.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../camera_capture/presentation/widgets/camera_action_button.dart';
import '../../../camera_capture/presentation/widgets/camera_message_view.dart';
import '../../../camera_capture/presentation/widgets/camera_screen_layout.dart';
import '../cubit/detection_stage.dart';
import '../cubit/live_detection_cubit.dart';
import '../cubit/live_detection_state.dart';

class LiveDetectionBody extends StatefulWidget {
  const LiveDetectionBody({super.key});

  @override
  State<LiveDetectionBody> createState() => _LiveDetectionBodyState();
}

class _LiveDetectionBodyState extends State<LiveDetectionBody> {
  @override
  void initState() {
    super.initState();
    context.read<LiveDetectionCubit>().start();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<LiveDetectionCubit, LiveDetectionState>(builder: _view);

  Widget _view(BuildContext context, LiveDetectionState state) {
    final cubit = context.read<LiveDetectionCubit>();
    final texts = cubit.texts;
    final stage = state.stage;
    if (stage == DetectionStage.running) {
      return CameraScreenLayout(
        content: ClipRRect(
          borderRadius: BorderRadius.circular(AppDimens.radius),
          child: cubit.session.buildPreview(context),
        ).asImage(texts.previewLabel),
        message: [
          if (cubit.warningsOn) texts.warningsOn,
          if (state.paused)
            texts.pausedMessage
          else if (state.mentions.isEmpty)
            texts.spoken(stage)
          else
            texts.sentence(state.mentions),
        ].join('\n'),
        actions: [
          CameraActionButton(
            label: state.paused ? texts.resumeAction : texts.pauseAction,
            onTap: state.paused ? cubit.resume : cubit.pause,
          ),
          CameraActionButton(label: texts.stopAction, onTap: cubit.stop),
        ],
      );
    }
    if (stage.canRestart) {
      return CameraMessageView(
        message: texts.spoken(stage),
        trailing: CameraActionButton(
          label: texts.startAction,
          onTap: cubit.start,
        ),
      );
    }
    return CameraMessageView(
      message: texts.spoken(stage),
      leading: stage.isActive
          ? const CircularProgressIndicator().decorative()
          : null,
    );
  }
}
