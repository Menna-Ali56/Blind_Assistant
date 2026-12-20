import 'dart:async';

import '../../../core/audio/audio_format.dart';
import '../../../core/errors/errors.dart';
import '../../../core/tasks/task_cancel_token.dart';
import '../../dev_tools/voice_lab/voice_lab_model_paths.dart';
import '../../dev_tools/voice_lab/voice_lab_models.dart';
import '../../dev_tools/voice_lab/voice_lab_worker_messages.dart';
import '../../dev_tools/voice_lab/voice_lab_workers.dart';
import 'local_voice_settings.dart';
import 'pcm16_converter.dart';

typedef VoiceInventoryLoader = Future<VoiceLabModelInventory> Function();

abstract interface class LocalSpeechTranscriber {
  Future<void> warmup();
  Future<String> transcribe(AudioClip clip, {required TaskCancelToken cancel});
  Future<void> dispose();
}

/// Runs Voice Lab Silero VAD and Omnilingual ASR workers for assistant clips
class SherpaLocalTranscriber implements LocalSpeechTranscriber {
  SherpaLocalTranscriber({
    this._inspect = VoiceLabModelPaths.inspect,
    VoiceLabWorkers? workers,
  }) : _workers = workers ?? VoiceLabWorkers();

  final VoiceInventoryLoader _inspect;
  final VoiceLabWorkers _workers;
  Future<void>? _initFuture;
  Completer<String>? _pending;

  @override
  Future<void> warmup() => _ensureReady().catchError((_) {});

  Future<void> _ensureReady() => _initFuture ??= _start();

  Future<void> _start() async {
    try {
      final inv = await _inspect();
      if (!inv.isReady) {
        throw const ModelException(
          message: LocalVoiceSettings.modelsMissingMessage,
          code: LocalVoiceSettings.modelsMissingCode,
        );
      }
      await _workers.spawn(
        modelPath: inv.asrModelPath,
        tokensPath: inv.asrTokensPath,
        sileroVadPath: inv.sileroVadPath,
        minSpeechDuration: LocalVoiceSettings.minSpeechDuration,
        minSilenceDuration: LocalVoiceSettings.minSilenceDuration,
        onModelLoaded: (_) {},
        onSpeechChanged: (_) {},
        onSegmentDecoded: (m) => _finish(text: m.text.trim()),
        onError: (msg) => _finish(error: SpeechException(message: msg)),
      );
    } catch (_) {
      _initFuture = null;
      rethrow;
    }
  }

  void _finish({String? text, Object? error}) {
    final p = _pending;
    if (p == null || p.isCompleted) return;
    error != null ? p.completeError(error) : p.complete(text ?? '');
  }

  Future<String> _wait(Duration limit) => (_pending = Completer<String>())
      .future
      .timeout(limit, onTimeout: () => '');

  @override
  Future<String> transcribe(
    AudioClip clip, {
    required TaskCancelToken cancel,
  }) async {
    await _ensureReady();
    cancel.throwIfCancelled();
    final samples = Pcm16Converter.toFloat(clip.pcm);
    if (samples.isEmpty) return '';
    final vad = _wait(LocalVoiceSettings.vadWait);
    _workers.vadPort
      ?..send(const ResetVadMsg())
      ..send(AudioSamplesMsg(samples))
      ..send(const FlushVadMsg());
    final text = await vad;
    if (text.isNotEmpty) return text;
    cancel.throwIfCancelled();
    final direct = _wait(LocalVoiceSettings.decodeTimeout);
    _workers.asrPort?.send(DecodeSegmentMsg(samples: samples));
    return direct;
  }

  @override
  Future<void> dispose() {
    _initFuture = null;
    return _workers.dispose();
  }
}
