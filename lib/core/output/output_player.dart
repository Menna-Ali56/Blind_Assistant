import 'dart:async';

import '../feedback/cue_output.dart';
import '../feedback/feedback_cue.dart';
import '../feedback/no_cue_output.dart';
import 'audio_focus.dart';
import 'output_channel.dart';
import 'output_guard.dart';
import 'output_message.dart';
import 'output_timing.dart';

/// Plays one message at a time and can be cut at any moment
///
/// An urgent message starts its tone and haptic at once and waits only a
/// short limited time for the old sound to stop. A routine message plays its
/// tone first and then speaks.
class OutputPlayer {
  OutputPlayer(this._channel, this._focus, this._cues, this._guard);

  final OutputChannel _channel;
  final AudioFocus _focus;
  final CueOutput _cues;
  final OutputGuard _guard;

  OutputMessage? _current;
  Completer<void>? _signal;
  Future<void>? _stopping;
  bool _hasFocus = false;

  bool get isPlaying => _current != null;

  /// The message being spoken or null when it was already told to stop
  OutputMessage? get active => (_signal?.isCompleted ?? true) ? null : _current;

  Future<void> play(OutputMessage message) async {
    final signal = Completer<void>();
    _current = message;
    _signal = signal;
    try {
      message.priority.isUrgent
          ? await _playNow(message, signal)
          : await _playInTurn(message, signal);
    } finally {
      _current = null;
      _signal = null;
    }
  }

  Future<void> stop() {
    final signal = _signal;
    if (_current == null || signal == null) return Future<void>.value();
    if (!signal.isCompleted) signal.complete();
    late final Future<void> stopping;
    stopping = _stopAll().whenComplete(() {
      if (identical(_stopping, stopping)) _stopping = null;
    });
    return _stopping = stopping;
  }

  Future<void> releaseFocus() async {
    if (!_hasFocus) return;
    _hasFocus = false;
    if (_focus is! NoAudioFocus) await _guard.run(_focus.release);
  }

  Future<void> _playNow(OutputMessage message, Completer<void> signal) async {
    _playCue(message)?.ignore();
    _playHaptic(message)?.ignore();
    final waits = [?_stopping, ?_takeFocus()];
    if (waits.isNotEmpty) {
      await Future.wait(
        waits,
      ).timeout(OutputTiming.urgentWaitLimit, onTimeout: () => const []);
    }
    if (!signal.isCompleted) await _speak(message, signal);
  }

  // every wait ends when the message is cut so nothing delays a warning
  Future<void> _playInTurn(
    OutputMessage message,
    Completer<void> signal,
  ) async {
    final steps = <Future<void>? Function()>[
      () => _stopping,
      _takeFocus,
      () => _playCue(message),
      () => _playHaptic(message),
    ];
    for (final step in steps) {
      final work = step();
      if (work != null) await Future.any<void>([work, signal.future]);
      if (signal.isCompleted) return;
    }
    await _speak(message, signal);
  }

  Future<void> _speak(OutputMessage message, Completer<void> signal) async {
    final spoken = _guard.run(
      () => _channel.speak(
        message.text,
        languageCode: message.languageCode,
        priority: message.priority,
      ),
    );
    final cut = signal.future.then((_) => false);
    if (await Future.any<bool>([spoken, cut])) message.onHeard?.call();
  }

  // these give null when there is nothing to do
  Future<void>? _takeFocus() {
    if (_hasFocus) return null;
    _hasFocus = true;
    return _focus is NoAudioFocus ? null : _guard.run(_focus.acquire);
  }

  Future<void>? _playCue(OutputMessage message) {
    final cue = message.cue ?? FeedbackCue.forPriority(message.priority);
    if (cue == null || _cues is NoCueOutput) return null;
    return _guard.run(() => _cues.play(cue));
  }

  Future<void>? _playHaptic(OutputMessage message) {
    if (message.haptic == OutputHaptic.none) return null;
    return _guard.run(() => _channel.haptic(message.haptic));
  }

  Future<void> _stopAll() => Future.wait([
    _guard.run(_channel.stop),
    if (_cues is! NoCueOutput) _guard.run(_cues.cancel),
  ]);
}
