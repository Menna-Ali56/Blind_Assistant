import '../entities/obstacle_warning.dart';
import '../entities/warning_level.dart';

/// Stops one obstacle from giving many warnings and drops one frame noise
/// A higher level always goes out at once
class WarningFilter {
  WarningFilter({
    required this.confirmFrames,
    required this.dangerConfirmFrames,
    required this.repeatAfter,
    required this.clearFrames,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final int confirmFrames;
  final int dangerConfirmFrames;
  final Duration repeatAfter;
  final int clearFrames;
  final DateTime Function() _now;

  ObstacleWarning? _candidate;
  int _streak = 0;
  int _missed = 0;
  ObstacleWarning? _last;
  DateTime? _lastAt;

  ObstacleWarning? pass(ObstacleWarning? top) {
    if (top == null) {
      _onMiss();
      return null;
    }
    _missed = 0;
    _track(top);
    if (_streak < _needed(top.level)) return null;
    if (_isRepeat(top)) return null;
    _last = top;
    _lastAt = _now();
    return top;
  }

  void reset() {
    _candidate = null;
    _streak = 0;
    _missed = 0;
    _last = null;
    _lastAt = null;
  }

  void _onMiss() {
    _candidate = null;
    _streak = 0;
    _missed++;
    if (_missed < clearFrames) return;
    _last = null;
    _lastAt = null;
  }

  void _track(ObstacleWarning top) {
    final candidate = _candidate;
    final same = candidate != null && candidate.sameObject(top);
    _streak = same ? _streak + 1 : 1;
    _candidate = top;
  }

  int _needed(WarningLevel level) =>
      level == WarningLevel.danger ? dangerConfirmFrames : confirmFrames;

  bool _isRepeat(ObstacleWarning top) {
    final last = _last;
    final lastAt = _lastAt;
    if (last == null || lastAt == null) return false;
    if (_now().difference(lastAt) >= repeatAfter) return false;
    if (top.level.isAbove(last.level)) return false;
    if (last.level.isAbove(top.level)) return true;
    return top.sameObject(last);
  }
}
