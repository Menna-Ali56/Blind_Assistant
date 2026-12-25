import 'package:flutter/material.dart';

import '../../../../core/accessibility/semantics_extension.dart';
import '../../domain/interaction/voice_phase.dart';
import '../constants/assistant_dimens.dart';
import '../texts/voice_assistant_texts.dart';

class AssistantMicButton extends StatelessWidget {
  const AssistantMicButton({
    super.key,
    required this.phase,
    required this.texts,
    required this.onTap,
  });

  final VoicePhase phase;
  final VoiceAssistantTexts texts;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final idle = phase == VoicePhase.idle;
    final inner = phase == VoicePhase.listening ? colors.error : colors.primary;
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: _ring(
        size: AssistantDimens.outerRingSize,
        color: colors.primary.withValues(alpha: AssistantDimens.outerRingAlpha),
        child: _ring(
          size: AssistantDimens.middleRingSize,
          color: colors.surfaceContainer,
          border: Border.all(
            color: colors.primary.withValues(
              alpha: AssistantDimens.middleRingAlpha,
            ),
            width: AssistantDimens.ringBorderWidth,
          ),
          child: _ring(
            size: AssistantDimens.innerButtonSize,
            color: inner,
            child: _symbol(colors, idle: idle),
          ),
        ),
      ),
    ).asButton(
      label: idle ? texts.startRecordingLabel : texts.stopAssistantLabel,
      hint: idle ? texts.startRecordingHint : texts.stopAssistantHint,
      onTap: onTap,
    );
  }

  Widget _symbol(ColorScheme colors, {required bool idle}) {
    if (phase == VoicePhase.processing) {
      return SizedBox.square(
        dimension: AssistantDimens.loaderSize,
        child: CircularProgressIndicator(color: colors.onPrimary),
      );
    }
    return Icon(
      idle ? Icons.mic_none_rounded : Icons.stop_rounded,
      size: AssistantDimens.micIconSize,
      color: phase == VoicePhase.listening ? colors.onError : colors.onPrimary,
    );
  }

  Widget _ring({
    required double size,
    required Color color,
    required Widget child,
    BoxBorder? border,
  }) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color,
      border: border,
    ),
    child: child,
  );
}
