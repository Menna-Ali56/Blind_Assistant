import '../entities/obstacle_track.dart';
import '../entities/obstacle_warning.dart';
import '../entities/repeat_rules.dart';
import '../entities/warning_level.dart';

/// Tells about each thing once while it stays in its place
///
/// It is told again at once when it comes closer, and a new thing is never
/// held back by an old one. One frame noise is dropped.
class WarningFilter {
  WarningFilter(this.rules, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final RepeatRules rules;
  final DateTime Function() _now;
  final List<ObstacleTrack> _tracks = [];

  ObstacleTrack? _speaking;
  ObstacleWarning? _sent;
  DateTime? _sentAt;

  /// Takes everything seen in one result with the most urgent first
  ObstacleWarning? pass(List<ObstacleWarning> seen) {
    final now = _now();
    _tracks.removeWhere(
      (track) => now.difference(track.seenAt) > rules.forgetAfter,
    );
    _follow(seen, now);
    if (_isLate(now)) _clearSent();
    for (final warning in seen) {
      final track = _tracks.firstWhere(
        (track) => identical(track.last, warning),
      );
      if (track.streak < _needed(warning.level)) continue;
      if (!track.isNews(rules) || !_mayGo(track, warning)) continue;
      track.wasSent = true;
      _speaking = track;
      _sent = warning;
      _sentAt = now;
      return warning;
    }
    return null;
  }

  /// The user heard [warning] to its end, only now it counts as told
  void heard(ObstacleWarning warning) {
    if (!identical(warning, _sent)) return;
    _speaking?.markTold(warning);
    _clearSent();
  }

  void reset() {
    _tracks.clear();
    _clearSent();
  }

  void _follow(List<ObstacleWarning> seen, DateTime now) {
    final free = [..._tracks];
    for (final warning in seen) {
      final at = free.indexWhere(
        (track) => track.isSameThing(warning, now, rules),
      );
      if (at < 0) {
        _tracks.add(ObstacleTrack(warning, now));
      } else {
        free.removeAt(at).see(warning, now, rules);
      }
    }
    for (final track in free) {
      track.miss();
    }
  }

  /// A thing that was never sent may cut a warning of its own level
  bool _mayGo(ObstacleTrack track, ObstacleWarning warning) {
    final sent = _sent;
    if (sent == null || warning.level.isAbove(sent.level)) return true;
    return !track.wasSent && !sent.level.isAbove(warning.level);
  }

  bool _isLate(DateTime now) {
    final sentAt = _sentAt;
    return sentAt != null && now.difference(sentAt) > rules.retryAfter;
  }

  void _clearSent() {
    _speaking = null;
    _sent = null;
    _sentAt = null;
  }

  int _needed(WarningLevel level) => level == WarningLevel.danger
      ? rules.dangerConfirmFrames
      : rules.confirmFrames;
}
