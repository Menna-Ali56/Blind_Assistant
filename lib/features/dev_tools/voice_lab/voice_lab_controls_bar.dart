import 'package:flutter/material.dart';

import 'texts/voice_lab_texts.dart';

class VoiceLabControlsBar extends StatelessWidget {
  const VoiceLabControlsBar({
    super.key,
    required this.texts,
    required this.isReady,
    required this.isRecording,
    required this.onToggleRecording,
  });

  final VoiceLabTexts texts;
  final bool isReady;
  final bool isRecording;
  final VoidCallback onToggleRecording;

  @override
  Widget build(BuildContext context) {
    final label = isRecording ? texts.stopLabel : texts.startLabel;
    final hint = isRecording ? texts.stopHint : texts.startHint;
    final enabled = isReady || isRecording;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      hint: hint,
      onTap: enabled ? onToggleRecording : null,
      excludeSemantics: true,
      child: FilledButton.icon(
        onPressed: enabled ? onToggleRecording : null,
        icon: Icon(isRecording ? Icons.stop : Icons.mic),
        label: Text(label),
      ),
    );
  }
}
