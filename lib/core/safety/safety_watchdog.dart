import 'dart:async';

import '../constants/app_defaults.dart';
import '../errors/errors.dart';

class SafetyWatchdog {
  SafetyWatchdog({
    required this._supervisor,
    DateTime Function()? now,
    this.checkEvery = AppDefaults.watchdogInterval,
  }) : _now = now ?? DateTime.now;

  final ErrorSupervisor _supervisor;
  final DateTime Function() _now;
  final Duration checkEvery;
  final List<WatchdogHandle> _handles = [];
  Timer? _timer;

  int get activeCount => _handles.length;

  WatchdogHandle watch(
    String name, {
    required Duration timeout,
    Duration? firstTimeout,
    void Function()? onStall,
  }) {
    final handle = WatchdogHandle._(
      name: name,
      timeout: timeout,
      firstTimeout: firstTimeout ?? timeout,
      now: _now,
      onStall: onStall,
      onRelease: _remove,
    );
    _handles.add(handle);
    _timer ??= Timer.periodic(checkEvery, (_) => check());
    return handle;
  }

  void check() {
    final now = _now();
    for (final handle in List.of(_handles)) {
      if (handle._isOverdue(now)) _stall(handle);
    }
  }

  Future<void> stop() async {
    _timer?.cancel();
    _timer = null;
    _handles.clear();
  }

  void _stall(WatchdogHandle handle) {
    handle._stalled = true;
    _supervisor.reportFailure(const StallFailure(), source: handle.name);
    // never throw from the safety path
    try {
      handle._onStall?.call();
    } catch (_) {}
  }

  void _remove(WatchdogHandle handle) {
    _handles.remove(handle);
    if (_handles.isEmpty) {
      _timer?.cancel();
      _timer = null;
    }
  }
}

class WatchdogHandle {
  WatchdogHandle._({
    required this.name,
    required this.timeout,
    required this.firstTimeout,
    required DateTime Function() now,
    required this._onRelease,
    this._onStall,
  }) : _now = now,
       _lastBeat = now();

  final String name;
  final Duration timeout;

  /// The first beat also waits for the camera and the model to get going
  final Duration firstTimeout;
  final DateTime Function() _now;
  final void Function(WatchdogHandle handle) _onRelease;
  final void Function()? _onStall;

  DateTime _lastBeat;
  bool _started = false;
  bool _suspended = false;
  bool _stalled = false;
  bool _released = false;

  bool get isStalled => _stalled;

  /// The feature is alive, a beat after a stall means it recovered
  void beat() {
    if (_released) return;
    _lastBeat = _now();
    _started = true;
    _stalled = false;
  }

  /// Not watched while the feature waits on purpose, like speaking or paused
  void suspend() => _suspended = true;

  void resume() {
    _suspended = false;
    beat();
  }

  void release() {
    if (_released) return;
    _released = true;
    _onRelease(this);
  }

  bool _isOverdue(DateTime now) =>
      !_released &&
      !_suspended &&
      !_stalled &&
      now.difference(_lastBeat) > (_started ? timeout : firstTimeout);
}
