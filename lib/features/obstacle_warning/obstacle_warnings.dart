import 'dart:async';

import '../cane_disclaimer/domain/repositories/mobility_gate.dart';
import '../object_detection/domain/entities/detected_object.dart';
import 'domain/usecases/pick_warning.dart';
import 'domain/usecases/warning_filter.dart';
import 'presentation/obstacle_voice.dart';

/// Turns each camera frame result into at most one spoken warning
/// It never says the path is clear because the detector can miss things
class ObstacleWarnings {
  ObstacleWarnings({
    required this._pick,
    required this._filter,
    required this._voice,
    required this._gate,
  });

  final PickWarning _pick;
  final WarningFilter _filter;
  final ObstacleVoice _voice;
  final MobilityGate _gate;

  void start() {
    if (_gate.isOpen) unawaited(_voice.prepare());
  }

  /// Called when the app opens, does nothing before the safety notice
  /// is accepted
  Future<void> prepareEarly() async {
    if (await _gate.check()) await _voice.prepare();
  }

  void onFrame(List<DetectedObject> found) {
    if (!_gate.isOpen) return;
    final warning = _filter.pass(_pick(found));
    if (warning != null) _voice.say(warning);
  }

  void stop() {
    _filter.reset();
    _voice.stop();
  }
}
