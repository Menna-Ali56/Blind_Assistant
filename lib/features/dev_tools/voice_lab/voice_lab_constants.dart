import 'package:flutter/painting.dart';

abstract final class VoiceLabModelFiles {
  static const String modelsFolder = 'voice_models';
  static const String vadModel = 'silero_vad.onnx';
  static const String asrModel = 'omnilingual_asr_int8.onnx';
  static const String asrSha256 =
      'e7c4e54ee4c4c47829cc6667d5d00ed8ea7bef1dcfeef0fce766f77752a2726c';
  static const String asrTokens = 'omnilingual_tokens.txt';
}

abstract final class VoiceLabVadDefaults {
  static const int sampleRate = 16000;
  static const int windowSize = 512;
  static const int maxSpeechSeconds = 10;
  static const double maxSpeechDuration = 10.0;
  static const int maxSegmentSamples = maxSpeechSeconds * sampleRate;
  static const int rollingCapacitySamples = 60 * sampleRate;
  static const double vadBufferSeconds = 30.0;
  static const int vadBufferCapacitySamples = 30 * sampleRate;
  static const double threshold = 0.5;
  static const double minSpeechDuration = 0.25;
  static const double minSilenceDuration = 0.5;
  static const int padMs = 300;
  static const int numThreads = 2;
}

abstract final class VoiceLabDimens {
  static const EdgeInsets cardPadding = EdgeInsets.all(10);
  static const double gap = 8;
  static const double tinyGap = 6;
  static const double wrapGap = 12;
  static const double statusIconSize = 18;
}
