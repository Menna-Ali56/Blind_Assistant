import 'package:flutter/material.dart';

import 'texts/voice_lab_texts.dart';
import 'voice_lab_constants.dart';
import 'voice_lab_models.dart';

final RegExp _arabicCharsRe = RegExp(r'[\u0600-\u06FF]');

class VoiceLabTranscriptTile extends StatelessWidget {
  const VoiceLabTranscriptTile({
    super.key,
    required this.texts,
    required this.entry,
  });

  final VoiceLabTexts texts;
  final VoiceLabTranscriptEntry entry;

  @override
  Widget build(BuildContext context) {
    final shownText = entry.text.isEmpty ? texts.emptyTextValue : entry.text;
    final isRtl = _arabicCharsRe.hasMatch(shownText);
    return Semantics(
      container: true,
      label: texts.resultSemantics(
        shownText,
        entry.durationSec,
        entry.decodeMs,
        entry.rtf,
      ),
      child: Card(
        child: Padding(
          padding: VoiceLabDimens.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Directionality(
                textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
                child: Text(
                  shownText,
                  textAlign: isRtl ? TextAlign.right : TextAlign.left,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: VoiceLabDimens.tinyGap),
              Text(
                texts.metricsLine(entry.durationSec, entry.decodeMs, entry.rtf),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
