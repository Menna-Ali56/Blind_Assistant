part of 'safety_watchdog.dart';

class WatchdogHandle {
  WatchdogHandle._({
    required this.name,
    required this.timeout,
    required this.firstTimeout,
    required DateTime Function() now,
    required this._onRelease,
    required this._outside,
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
  final OutsideGuard _outside;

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
    _outside.beat();
  }

  /// Not watched while the feature waits on purpose, like speaking or paused
  void suspend() {
    _suspended = true;
    _outside.suspend();
  }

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
