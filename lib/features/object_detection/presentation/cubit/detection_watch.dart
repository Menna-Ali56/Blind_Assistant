import '../../../../core/safety/safety_watchdog.dart';
import '../../data/detector_settings.dart';

/// Tells when no detection finished for too long
class DetectionWatch {
  DetectionWatch(this._watchdog, {required this._onStall});

  final SafetyWatchdog? _watchdog;
  final void Function() _onStall;
  WatchdogHandle? _handle;

  void start() {
    stop();
    _handle = _watchdog?.watch(
      DetectorSettings.reportSource,
      timeout: DetectorSettings.stallTimeout,
      onStall: _onStall,
    );
  }

  void beat() => _handle?.beat();

  void suspend() => _handle?.suspend();

  void resume() => _handle?.resume();

  void stop() {
    _handle?.release();
    _handle = null;
  }
}
