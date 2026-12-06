import 'dart:isolate';

import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import 'rolling_audio_buffer.dart';
import 'voice_lab_constants.dart';
import 'voice_lab_worker_messages.dart';

Future<void> vadWorkerEntry(VadInitRequest req) async {
  await sherpa.initBindingsAsync();
  final receivePort = ReceivePort();
  sherpa.VoiceActivityDetector? vad;
  sherpa.CircularBuffer? buffer;
  try {
    final config = sherpa.VadModelConfig(
      sileroVad: sherpa.SileroVadModelConfig(
        model: req.sileroVadPath,
        threshold: VoiceLabVadDefaults.threshold,
        minSilenceDuration: VoiceLabVadDefaults.minSilenceDuration,
        minSpeechDuration: VoiceLabVadDefaults.minSpeechDuration,
        windowSize: VoiceLabVadDefaults.windowSize,
        maxSpeechDuration: VoiceLabVadDefaults.maxSpeechDuration,
      ),
      sampleRate: VoiceLabVadDefaults.sampleRate,
      numThreads: 1,
      debug: false,
    );
    vad = sherpa.VoiceActivityDetector(
      config: config,
      bufferSizeInSeconds: VoiceLabVadDefaults.vadBufferSeconds,
    );
    buffer = sherpa.CircularBuffer(
      capacity: VoiceLabVadDefaults.vadBufferCapacitySamples,
    );
    req.uiPort.send(receivePort.sendPort);
  } catch (error) {
    buffer?.free();
    vad?.free();
    req.uiPort.send(WorkerErrorMsg('$error'));
    receivePort.close();
    return;
  }

  final activeVad = vad, activeBuffer = buffer;
  final rolling = RollingAudioBuffer(
    capacitySamples: VoiceLabVadDefaults.rollingCapacitySamples,
  );
  const padSamples =
      (VoiceLabVadDefaults.padMs * VoiceLabVadDefaults.sampleRate) ~/ 1000;
  var lastSpeaking = false;

  void drainSegments() {
    while (!activeVad.isEmpty()) {
      final seg = activeVad.front();
      activeVad.pop();
      if (seg.samples.isEmpty) continue;
      final padded = rolling.slicePadded(
        startSample: seg.start,
        rawLength: seg.samples.length,
        padSamples: padSamples,
        maxSamples: VoiceLabVadDefaults.maxSegmentSamples,
      );
      if (padded.isNotEmpty) {
        req.asrPort.send(DecodeSegmentMsg(samples: padded));
      }
    }
  }

  void updateSpeaking(bool next) {
    if (next == lastSpeaking) return;
    lastSpeaking = next;
    req.uiPort.send(SpeechActivityMsg(next));
  }

  await for (final msg in receivePort) {
    if (msg is ShutdownMsg) {
      activeBuffer.free();
      activeVad.free();
      receivePort.close();
      msg.ack?.send(null);
      return;
    }
    if (msg is ResetVadMsg) {
      activeBuffer.reset();
      activeVad.reset();
      rolling.reset();
      updateSpeaking(false);
    } else if (msg is FlushVadMsg) {
      activeVad.flush();
      drainSegments();
      updateSpeaking(false);
    } else if (msg is AudioSamplesMsg) {
      activeBuffer.push(msg.samples);
      while (activeBuffer.size >= VoiceLabVadDefaults.windowSize) {
        final chunk = activeBuffer.get(
          startIndex: activeBuffer.head,
          n: VoiceLabVadDefaults.windowSize,
        );
        activeBuffer.pop(VoiceLabVadDefaults.windowSize);
        rolling.push(chunk);
        activeVad.acceptWaveform(chunk);
        updateSpeaking(activeVad.isDetected());
        drainSegments();
      }
    }
  }
}
