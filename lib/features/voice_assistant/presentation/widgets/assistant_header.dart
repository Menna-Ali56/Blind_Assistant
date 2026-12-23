import 'package:flutter/material.dart';

import '../../../../core/accessibility/semantics_extension.dart';
import '../../../../core/theme/text_tracking.dart';
import '../constants/assistant_dimens.dart';
import '../texts/voice_assistant_texts.dart';

class AssistantHeader extends StatelessWidget {
  const AssistantHeader({super.key, required this.texts});

  final VoiceAssistantTexts texts;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final styles = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          texts.eyebrow,
          style: styles.labelLarge?.copyWith(
            color: colors.primary,
            letterSpacing: letterTrackingOf(
              context,
              AssistantDimens.eyebrowTracking,
            ),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AssistantDimens.tinyGap),
        Text(texts.pageTitle, style: styles.headlineMedium).asHeader(),
        const SizedBox(height: AssistantDimens.sectionGap),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: AssistantDimens.avatarRadius,
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              child: const Icon(
                Icons.visibility_outlined,
                size: AssistantDimens.avatarIconSize,
              ),
            ).decorative(),
            const SizedBox(width: AssistantDimens.avatarGap),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(AssistantDimens.bubblePadding),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(
                    AssistantDimens.bubbleRadius,
                  ),
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Text(texts.greeting, style: styles.bodyLarge),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
