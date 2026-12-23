import 'package:flutter/material.dart';

import '../../../../core/errors/errors.dart';
import '../../domain/interaction/voice_interaction_state.dart';
import '../../domain/interaction/voice_phase.dart';
import '../constants/assistant_dimens.dart';
import '../texts/voice_assistant_texts.dart';

/// Not a live region because a cue or speech already marks each change and
/// the screen reader would talk into the open microphone
class AssistantStatusText extends StatelessWidget {
  const AssistantStatusText({
    super.key,
    required this.state,
    required this.texts,
    required this.languageCode,
    this.permissionMessage,
  });

  final VoiceInteractionState state;
  final VoiceAssistantTexts texts;
  final String languageCode;
  final String? permissionMessage;

  String get _title => switch (state.phase) {
    VoicePhase.idle => texts.phaseIdleTitle,
    VoicePhase.listening => texts.phaseListeningTitle,
    VoicePhase.processing => texts.phaseProcessingTitle,
    VoicePhase.speaking =>
      state.failure == null ? texts.phaseSpeakingTitle : texts.phaseErrorTitle,
  };

  String get _details {
    final failure = state.failure;
    return switch (state.phase) {
      VoicePhase.idle =>
        permissionMessage ??
            (state.standby ? texts.idleStandbyHint : texts.idleTapHint),
      VoicePhase.listening => texts.listeningHint,
      VoicePhase.processing => texts.processingHint,
      VoicePhase.speaking =>
        failure == null
            ? texts.speakingHint
            : ErrorPresentation.from(
                failure,
                languageCode: languageCode,
                messages: const ErrorMessageMapper(),
              ).spoken,
    };
  }

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(_title, textAlign: TextAlign.center, style: styles.headlineSmall),
        const SizedBox(height: AssistantDimens.tinyGap),
        Text(
          _details,
          textAlign: TextAlign.center,
          style: styles.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
