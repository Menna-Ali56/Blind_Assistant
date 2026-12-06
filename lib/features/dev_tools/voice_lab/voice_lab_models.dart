import 'dart:io';

import 'voice_lab_constants.dart';

class VoiceLabModelInventory {
  const VoiceLabModelInventory({
    required this.filesDir,
    required this.modelsDir,
    required this.sileroVadPath,
    required this.hasSileroVad,
    required this.asrModelPath,
    required this.hasAsrModel,
    required this.asrTokensPath,
    required this.hasAsrTokens,
  });

  final String filesDir;
  final String modelsDir;
  final String sileroVadPath;
  final bool hasSileroVad;
  final String asrModelPath;
  final bool hasAsrModel;
  final String asrTokensPath;
  final bool hasAsrTokens;

  bool get isReady => hasSileroVad && hasAsrModel && hasAsrTokens;

  String? get firstMissingFile {
    if (!hasSileroVad) return VoiceLabModelFiles.vadModel;
    if (!hasAsrModel) return VoiceLabModelFiles.asrModel;
    if (!hasAsrTokens) return VoiceLabModelFiles.asrTokens;
    return null;
  }
}

class VoiceLabTranscriptEntry {
  const VoiceLabTranscriptEntry({
    required this.timestamp,
    required this.text,
    required this.durationSec,
    required this.decodeMs,
    required this.rtf,
  });

  final DateTime timestamp;
  final String text;
  final double durationSec;
  final int decodeMs;
  final double rtf;
}

class VoiceLabRssSnapshot {
  const VoiceLabRssSnapshot({required this.currentMb, required this.maxMb});

  factory VoiceLabRssSnapshot.now() {
    const bytesPerMb = 1024 * 1024;
    return VoiceLabRssSnapshot(
      currentMb: ProcessInfo.currentRss / bytesPerMb,
      maxMb: ProcessInfo.maxRss / bytesPerMb,
    );
  }

  final double currentMb;
  final double maxMb;
}
