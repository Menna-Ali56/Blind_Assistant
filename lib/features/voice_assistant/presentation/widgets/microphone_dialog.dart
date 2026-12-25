import 'package:flutter/material.dart';

import '../texts/voice_assistant_texts_lookup.dart';

/// True when the user wants to open the phone settings
Future<bool> showMicrophoneDialog(BuildContext context) async {
  final texts = voiceAssistantTextsFor(
    Localizations.localeOf(context).languageCode,
  );
  final open = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      scrollable: true,
      title: Text(texts.permissionDialogTitle),
      content: Text(texts.permissionDialogBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(texts.notNow),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(texts.openSettings),
        ),
      ],
    ),
  );
  return open ?? false;
}
