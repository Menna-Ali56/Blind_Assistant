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
  Future<void> _lastOrder = Future<void>.value();

  AudioPlayer _ensurePlayer() => _player ??= AudioPlayer();

  @override
  Future<void> play(Uint8List wav, {required Duration duration}) async {
    if (wav.isEmpty) return;
    _finishActive();
    final player = _ensurePlayer();
    final active = _active = Completer<void>();
    final sub = player.onPlayerComplete.listen((_) => _finishActive());
    Timer? timer;
    try {
      await _inOrder(() async {
        await (_configured ??= player.setAudioContext(_context));
        await player.stop();
        // a stop that came meanwhile wins, else old words play on their own
        if (active.isCompleted) return;
        final source = BytesSource(wav, mimeType: SherpaTtsSettings.wavMime);
        await player.play(source);
        timer = Timer(duration + SherpaTtsSettings.completionGrace, () {
          if (!active.isCompleted) active.complete();
        });
      });
      await active.future;
    } finally {
      timer?.cancel();
      await sub.cancel();
      if (identical(_active, active)) _active = null;
    }
  }

  @override
  Future<void> stop() async {
    _finishActive();
    final player = _player;
    if (player != null) await _inOrder(player.stop);
  }

  @override
  Future<void> dispose() async {
    _finishActive();
    final player = _player;
    _player = null;
    _configured = null;
    if (player != null) await _inOrder(player.dispose);
  }

  /// Orders reach the player one by one so a stop is never passed by a play
  Future<void> _inOrder(Future<void> Function() order) {
    final done = _lastOrder.then((_) => order());
    _lastOrder = done.then<void>((_) {}, onError: (Object _) {});
    return done;
  }

  void _finishActive() {
    final active = _active;
    if (active != null && !active.isCompleted) active.complete();
  }
}
