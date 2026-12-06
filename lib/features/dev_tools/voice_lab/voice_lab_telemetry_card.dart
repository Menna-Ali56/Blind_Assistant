import 'package:flutter/material.dart';

import 'texts/voice_lab_texts.dart';
import 'voice_lab_constants.dart';
import 'voice_lab_models.dart';

class VoiceLabTelemetryCard extends StatelessWidget {
  const VoiceLabTelemetryCard({
    super.key,
    required this.texts,
    required this.inventory,
    required this.loadTimeMs,
    required this.rss,
    required this.statusText,
    required this.isSpeaking,
  });

  final VoiceLabTexts texts;
  final VoiceLabModelInventory? inventory;
  final int? loadTimeMs;
  final VoiceLabRssSnapshot rss;
  final String statusText;
  final bool isSpeaking;

  @override
  Widget build(BuildContext context) {
    final inv = inventory;
    final missingFile = inv?.firstMissingFile;
    final loadText = loadTimeMs == null ? texts.notAvailable : '$loadTimeMs ms';
    return Semantics(
      container: true,
      liveRegion: true,
      label: texts.telemetrySemantics(
        statusText,
        loadText,
        rss.currentMb,
        rss.maxMb,
      ),
      child: Card(
        child: Padding(
          padding: VoiceLabDimens.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isSpeaking ? Icons.graphic_eq : Icons.memory,
                    size: VoiceLabDimens.statusIconSize,
                  ),
                  const SizedBox(width: VoiceLabDimens.gap),
                  Expanded(
                    child: Text(
                      statusText,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: VoiceLabDimens.tinyGap),
              Wrap(
                spacing: VoiceLabDimens.wrapGap,
                runSpacing: VoiceLabDimens.tinyGap,
                children: [
                  Text('${texts.loadPrefix}$loadText'),
                  Text(
                    '${texts.rssPrefix}${rss.currentMb.toStringAsFixed(1)} MB',
                  ),
                  Text(
                    '${texts.maxRssPrefix}${rss.maxMb.toStringAsFixed(1)} MB',
                  ),
                ],
              ),
              if (inv != null) ...[
                const SizedBox(height: VoiceLabDimens.tinyGap),
                SelectableText(
                  '${texts.modelsFolderPrefix}${inv.modelsDir}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (missingFile != null) ...[
                  const SizedBox(height: VoiceLabDimens.tinyGap),
                  Text(
                    texts.missingFileMessage(missingFile, inv.modelsDir),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
