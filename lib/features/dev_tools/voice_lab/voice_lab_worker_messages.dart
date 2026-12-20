import 'dart:isolate';
import 'dart:typed_data';

import 'voice_lab_constants.dart';

class AsrInitRequest {
  const AsrInitRequest({
    required this.readyPort,
    required this.uiPort,
    required this.modelPath,
    required this.tokensPath,
  });

  final SendPort readyPort;
  final SendPort uiPort;
  final String modelPath;
  final String tokensPath;
}

class VadInitRequest {
  const VadInitRequest({
    required this.uiPort,
    required this.asrPort,
    required this.sileroVadPath,
    this.minSpeechDuration = VoiceLabVadDefaults.minSpeechDuration,
    this.minSilenceDuration = VoiceLabVadDefaults.minSilenceDuration,
  });

  final SendPort uiPort;
  final SendPort asrPort;
  final String sileroVadPath;
  final double minSpeechDuration;
  final double minSilenceDuration;
}

class AudioSamplesMsg {
  const AudioSamplesMsg(this.samples);

  final Float32List samples;
}

class DecodeSegmentMsg {
  const DecodeSegmentMsg({required this.samples});

  final Float32List samples;
}

class ModelLoadedMsg {
  const ModelLoadedMsg(this.loadTimeMs);

  final int loadTimeMs;
}

class SegmentDecodedMsg {
  const SegmentDecodedMsg({
    required this.text,
    required this.durationSec,
    required this.decodeMs,
  });

  final String text;
  final double durationSec;
  final int decodeMs;
}

class SpeechActivityMsg {
  const SpeechActivityMsg(this.isSpeaking);

  final bool isSpeaking;
}

class WorkerErrorMsg {
  const WorkerErrorMsg(this.message);

  final String message;
}

class FlushVadMsg {
  const FlushVadMsg();
}

class ResetVadMsg {
  const ResetVadMsg();
}

class ShutdownMsg {
  const ShutdownMsg([this.ack]);

  final SendPort? ack;
}
