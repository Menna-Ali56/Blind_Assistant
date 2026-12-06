import 'package:flutter/material.dart';

import '../../../core/accessibility/semantics_extension.dart';
import 'texts/voice_lab_texts.dart';
import 'voice_lab_constants.dart';

class VoiceLabPermissionBanner extends StatelessWidget {
  const VoiceLabPermissionBanner({
    super.key,
    required this.texts,
    required this.permanentlyDenied,
    required this.onRequest,
    required this.onOpenSettings,
  });

  final VoiceLabTexts texts;
  final bool permanentlyDenied;
  final VoidCallback onRequest;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final buttonText = permanentlyDenied
        ? texts.settingsButton
        : texts.grantButton;
    final action = permanentlyDenied ? onOpenSettings : onRequest;
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: VoiceLabDimens.cardPadding,
        child: Row(
          children: [
            Expanded(
              child: Text(
                permanentlyDenied
                    ? texts.micBlocked
                    : texts.micPermissionNeeded,
              ),
            ),
            TextButton(
              onPressed: action,
              child: Text(buttonText),
            ).asButton(label: buttonText, onTap: action),
          ],
        ),
      ),
    );
  }
}
