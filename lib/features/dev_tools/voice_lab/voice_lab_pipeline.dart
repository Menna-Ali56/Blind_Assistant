import 'dart:async';
import 'dart:typed_data';

import 'package:record/record.dart';

import 'voice_lab_constants.dart';
import 'voice_lab_worker_messages.dart';
import 'voice_lab_workers.dart';

class VoiceLabPipeline {
  VoiceLabPipeline({
    required this.onModelLoaded,
    required this.onSpeechChanged,
    required this.onSegmentDecoded,
    required this.onError,
  });

  final void Function(int loadTimeMs) onModelLoaded;
  final void Function(bool isSpeaking) onSpeechChanged;
  final void Function(SegmentDecodedMsg segment) onSegmentDecoded;
  final void Function(String message) onError;

  final AudioRecorder _recorder = AudioRecorder();
  final VoiceLabWorkers _workers = VoiceLabWorkers();
  StreamSubscription<Uint8List>? _audioSub;
  bool _recording = false;
  bool _disposed = false;

  bool get isReady => _workers.isReady;
  bool get isRecording => _recording;

  Future<void> loadModel({
    required String modelPath,
    required String tokensPath,
    required String sileroVadPath,
  }) async {
    await stopRecording();
    if (_disposed) return;
    await _workers.spawn(
      modelPath: modelPath,
      tokensPath: tokensPath,
      sileroVadPath: sileroVadPath,
      onModelLoaded: onModelLoaded,
      onSpeechChanged: onSpeechChanged,
      onSegmentDecoded: onSegmentDecoded,
      onError: onError,
    );
  }

  Future<void> startRecording() async {
    if (_disposed || _recording || !isReady) return;
    _workers.vadPort?.send(const ResetVadMsg());
    const cfg = RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: VoiceLabVadDefaults.sampleRate,
      numChannels: 1,
    );
    final stream = await _recorder.startStream(cfg);
    _recording = true;
    _audioSub = stream.listen((bytes) {
      if (!_recording || bytes.length < 2) return;
      _workers.vadPort?.send(AudioSamplesMsg(_pcm16ToFloat(bytes)));
    }, onError: (Object error) => onError('$error'));
  }

  Future<void> stopRecording() async {
    if (!_recording) return;
    _recording = false;
    await _audioSub?.cancel();
    _audioSub = null;
    try {
      await _recorder.stop();
    } catch (_) {}
    _workers.vadPort?.send(const FlushVadMsg());
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await stopRecording();
    await _workers.dispose();
    await _recorder.dispose();
  }

  static Float32List _pcm16ToFloat(Uint8List bytes) {
    final bd = ByteData.sublistView(bytes);
    final out = Float32List(bytes.length ~/ 2);
    for (var i = 0; i < out.length; i++) {
      out[i] = bd.getInt16(i * 2, Endian.little) / 32768.0;
    }
    return out;
  }
}
