import 'package:flutter/material.dart';

import 'texts/voice_lab_texts.dart';
import 'voice_lab_constants.dart';
import 'voice_lab_controls_bar.dart';
import 'voice_lab_models.dart';
import 'voice_lab_permission_banner.dart';
import 'voice_lab_telemetry_card.dart';
import 'voice_lab_transcript_tile.dart';

class VoiceLabBody extends StatelessWidget {
  const VoiceLabBody({
    super.key,
    required this.texts,
    required this.inventory,
    required this.loadTimeMs,
    required this.rss,
    required this.statusText,
    required this.isSpeaking,
    required this.isReady,
    required this.isRecording,
    required this.micDenied,
    required this.micPermanentlyDenied,
    required this.entries,
    required this.onRequestMic,
    required this.onOpenSettings,
    required this.onToggleRecording,
  });

  final VoiceLabTexts texts;
  final VoiceLabModelInventory? inventory;
  final int? loadTimeMs;
  final VoiceLabRssSnapshot rss;
  final String statusText;
  final bool isSpeaking;
  final bool isReady;
  final bool isRecording;
  final bool micDenied;
  final bool micPermanentlyDenied;
  final List<VoiceLabTranscriptEntry> entries;
  final VoidCallback onRequestMic;
  final VoidCallback onOpenSettings;
  final VoidCallback onToggleRecording;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: VoiceLabDimens.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VoiceLabTelemetryCard(
            texts: texts,
            inventory: inventory,
            loadTimeMs: loadTimeMs,
            rss: rss,
            statusText: statusText,
            isSpeaking: isSpeaking,
          ),
          if (micDenied) ...[
            const SizedBox(height: VoiceLabDimens.gap),
            VoiceLabPermissionBanner(
              texts: texts,
              permanentlyDenied: micPermanentlyDenied,
              onRequest: onRequestMic,
              onOpenSettings: onOpenSettings,
            ),
          ],
          const SizedBox(height: VoiceLabDimens.gap),
          VoiceLabControlsBar(
            texts: texts,
            isReady: isReady,
            isRecording: isRecording,
            onToggleRecording: onToggleRecording,
          ),
          const SizedBox(height: VoiceLabDimens.gap),
          Expanded(
            child: entries.isEmpty
                ? Center(child: Text(texts.emptyTranscript))
                : ListView.separated(
                    itemCount: entries.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: VoiceLabDimens.gap),
                    itemBuilder: (_, i) => VoiceLabTranscriptTile(
                      texts: texts,
                      entry: entries[i],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
