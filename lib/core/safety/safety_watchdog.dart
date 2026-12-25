import 'dart:async';

import '../constants/app_defaults.dart';
import '../errors/errors.dart';
import 'outside_guard.dart';

part 'watchdog_handle.dart';

class SafetyWatchdog {
  SafetyWatchdog({
    required this._supervisor,
    DateTime Function()? now,
    this.checkEvery = AppDefaults.watchdogInterval,
    this._outside = const NoOutsideGuard(),
  }) : _now = now ?? DateTime.now;

  final ErrorSupervisor _supervisor;
  final DateTime Function() _now;
  final Duration checkEvery;

  /// Warns from another process when this one dies or hangs
  final OutsideGuard _outside;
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
      outside: _outside,
    );
    _outside.start(first: handle.firstTimeout, next: timeout);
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
    if (_handles.isNotEmpty) _outside.stop();
    _handles.clear();
  }

  void _stall(WatchdogHandle handle) {
    handle._stalled = true;
    // this process is alive and tells the user itself
    _outside.suspend();
    _supervisor.reportFailure(const StallFailure(), source: handle.name);
    // never throw from the safety path
    try {
      handle._onStall?.call();
    } catch (_) {}
  }

  void _remove(WatchdogHandle handle) {
    _handles.remove(handle);
    if (_handles.isEmpty) {
      _outside.stop();
      _timer?.cancel();
      _timer = null;
    }
  }
}
