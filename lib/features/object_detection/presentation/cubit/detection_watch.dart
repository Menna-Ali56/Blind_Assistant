import 'dart:async';

import '../../../../core/safety/safety_watchdog.dart';
import '../../../../core/safety/screen_awake.dart';
import '../../data/detector_settings.dart';
import '../../domain/entities/detector_limits.dart';

/// Tells when no detection finished for too long and keeps the screen on
/// because the phone closes the camera when it sleeps
class DetectionWatch {
  DetectionWatch(this._watchdog, {required this._onStall, this._screen});

  final SafetyWatchdog? _watchdog;
  final ScreenAwake? _screen;
  final void Function() _onStall;
  WatchdogHandle? _handle;
  bool _keepsOn = false;

  void start(DetectorLimits limits) {
    stop();
    _handle = _watchdog?.watch(
      DetectorSettings.reportSource,
      timeout: limits.stall,
      firstTimeout: limits.first,
      onStall: _onStall,
    );
    _keepOn(true);
  }

  void beat() => _handle?.beat();

  void suspend() {
    _handle?.suspend();
    _keepOn(false);
  }

  void resume() {
    _handle?.resume();
    _keepOn(true);
  }

  void stop() {
    _handle?.release();
    _handle = null;
    _keepOn(false);
  }

  void _keepOn(bool on) {
    if (on == _keepsOn) return;
    _keepsOn = on;
    final screen = _screen;
    if (screen != null) unawaited(screen.keepOn(on: on));
  }
}
