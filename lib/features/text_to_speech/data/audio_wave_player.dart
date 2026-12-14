import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';

import 'sherpa_tts_settings.dart';

abstract interface class WaveAudioPlayer {
  Future<void> play(Uint8List wav, {required Duration duration});

  Future<void> stop();

  Future<void> dispose();
}

/// Plays synthesized WAV bytes using the existing audioplayers dependency
class AudioplayersWavePlayer implements WaveAudioPlayer {
  AudioplayersWavePlayer({this._player});

  static final AudioContext _context = AudioContext(
    android: const AudioContextAndroid(
      audioFocus: AndroidAudioFocus.none,
      usageType: AndroidUsageType.assistanceAccessibility,
      contentType: AndroidContentType.speech,
    ),
  );

  AudioPlayer? _player;
  Future<void>? _configured;
  Completer<void>? _active;

  AudioPlayer _ensurePlayer() => _player ??= AudioPlayer();

  @override
  Future<void> play(Uint8List wav, {required Duration duration}) async {
    if (wav.isEmpty) return;
    final player = _ensurePlayer();
    await (_configured ??= player.setAudioContext(_context));
    _finishActive();
    final active = Completer<void>();
    _active = active;
    final sub = player.onPlayerComplete.listen((_) => _finishActive());
    final timer = Timer(
      duration + SherpaTtsSettings.completionGrace,
      _finishActive,
    );
    try {
      await player.stop();
      await player.play(BytesSource(wav, mimeType: SherpaTtsSettings.wavMime));
      await active.future;
    } finally {
      timer.cancel();
      await sub.cancel();
      if (identical(_active, active)) _active = null;
    }
  }

  @override
  Future<void> stop() async {
    _finishActive();
    final player = _player;
    if (player != null) await player.stop();
  }

  @override
  Future<void> dispose() async {
    _finishActive();
    final player = _player;
    _player = null;
    _configured = null;
    if (player != null) await player.dispose();
  }

  void _finishActive() {
    final active = _active;
    if (active != null && !active.isCompleted) active.complete();
  }
}
