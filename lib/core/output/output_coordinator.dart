import 'dart:async';

import '../feedback/cue_output.dart';
import '../feedback/no_cue_output.dart';
import 'audio_focus.dart';
import 'output_channel.dart';
import 'output_guard.dart';
import 'output_message.dart';
import 'output_player.dart';
import 'output_priority.dart';
import 'output_queue.dart';
import 'output_timing.dart';

/// Decides what is spoken now and what waits using the four priority levels
class OutputCoordinator {
  OutputCoordinator(
    OutputChannel channel, {
    this.focus = const NoAudioFocus(),
    this.cues = const NoCueOutput(),
    DateTime Function()? now,
    this.maxPending = defaultMaxPending,
    this.onChannelError,
  }) : _now = now ?? DateTime.now {
    _player = OutputPlayer(channel, focus, cues, OutputGuard(onChannelError));
    _interruptionSub = focus.interruptions.listen(
      (_) => unawaited(stopCurrent()),
    );
  }

  static const int defaultMaxPending = 10;

  final AudioFocus focus;
  final CueOutput cues;
  final DateTime Function() _now;
  final int maxPending;
  final OutputErrorHandler? onChannelError;

  final OutputQueue _queue = OutputQueue();
  final StreamController<bool> _busyChanges =
      StreamController<bool>.broadcast();
  late final OutputPlayer _player;
  StreamSubscription<void>? _interruptionSub;
  Timer? _quietTimer;
  bool _draining = false;
  bool _disposed = false;
  bool _wasBusy = false;

  bool get isSpeaking => _player.isPlaying;

  int get pendingCount => _queue.length;

  /// Ambient updates that still wait for quiet do not count
  bool get isBusy => _player.isPlaying || _queue.hasSpeech;

  Stream<bool> get busyChanges => _busyChanges.stream;

  void submit(OutputMessage message) {
    if (_disposed) return;
    _queue.dropReplaced(message);
    final active = _player.active;
    if (_isDuplicate(message, active)) return _notifyBusy();
    _queue
      ..add(message, _now())
      ..trimTo(maxPending);
    if (active != null && message.cuts(active)) unawaited(_player.stop());
    _quietTimer?.cancel();
    _quietTimer = null;
    unawaited(_drain());
    _notifyBusy();
  }

  /// Stops what is being spoken now. The next waiting message goes on.
  Future<void> stopCurrent() => _player.stop();

  /// Drops everything that belongs to [ownerId], waiting or speaking.
  void cancelOwner(String ownerId) {
    _queue.removeWhere((item) => item.message.ownerId == ownerId);
    if (_player.active?.ownerId == ownerId) unawaited(_player.stop());
    _notifyBusy();
  }

  void clear() {
    _queue.clear();
    unawaited(_player.stop());
    _notifyBusy();
  }

  Future<void> dispose() async {
    _disposed = true;
    _quietTimer?.cancel();
    _queue.clear();
    await _interruptionSub?.cancel();
    _interruptionSub = null;
    await _player.stop();
    await _player.releaseFocus();
    _notifyBusy();
    await _busyChanges.close();
  }

  bool _isDuplicate(OutputMessage message, OutputMessage? active) {
    if (_queue.holdsSpeech(message)) return true;
    return active != null &&
        active.sameSpeech(message) &&
        !active.isBelow(message);
  }

  void _notifyBusy() {
    final busy = isBusy;
    if (busy == _wasBusy) return;
    _wasBusy = busy;
    if (!_busyChanges.isClosed) _busyChanges.add(busy);
  }

  Future<void> _drain() async {
    if (_draining) return;
    _draining = true;
    while (true) {
      final next = _disposed ? null : _nextInTurn();
      if (next == null) break;
      await _player.play(next);
      _notifyBusy();
    }
    _draining = false;
    _notifyBusy();
    if (!_queue.hasSpeech) await _player.releaseFocus();
  }

  OutputMessage? _nextInTurn() {
    final first = _queue.firstLive(_now());
    if (first == null) return null;
    if (first.message.priority == OutputPriority.low && !_isQuiet()) {
      return null;
    }
    return _queue.removeFirst().message;
  }

  /// True after a short silence, otherwise asks again when it may be over
  bool _isQuiet() {
    final timer = _quietTimer;
    if (timer != null && !timer.isActive) {
      _quietTimer = null;
      return true;
    }
    _quietTimer ??= Timer(OutputTiming.quietGap, () => unawaited(_drain()));
    return false;
  }
}
