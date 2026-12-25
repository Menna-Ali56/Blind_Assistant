import 'obstacle_warning.dart';
import 'repeat_rules.dart';

/// One real thing followed from result to result
class ObstacleTrack {
  ObstacleTrack(this.last, this.seenAt);

  ObstacleWarning last;
  DateTime seenAt;

  /// Results in a row that show it
  int streak = 1;

  /// What the user already heard about it
  ObstacleWarning? _told;

  /// True when it was sent to the voice, heard or not
  bool wasSent = false;
  int _smaller = 0;

  bool isSameThing(ObstacleWarning next, DateTime now, RepeatRules rules) {
    if (next.labelId != last.labelId) return false;
    final box = last.box;
    final other = next.box;
    if (box.overlapWith(other) >= rules.sameOverlap) return true;
    return now.difference(seenAt) <= rules.stepTime &&
        (box.centerX - other.centerX).abs() <= rules.stepAside;
  }

  void see(ObstacleWarning next, DateTime now, RepeatRules rules) {
    last = next;
    seenAt = now;
    streak++;
    final told = _told;
    if (told == null) return;
    _smaller = next.size < told.size - rules.closerStep ? _smaller + 1 : 0;
    // it moved away, so coming back is worth telling
    if (_smaller >= rules.fartherFrames) markTold(next);
  }

  void miss() => streak = 0;

  void markTold(ObstacleWarning warning) {
    _told = warning;
    _smaller = 0;
  }

  bool isNews(RepeatRules rules) {
    final told = _told;
    if (told == null) return true;
    return last.level.isAbove(told.level) ||
        last.size >= told.size + rules.closerStep;
  }
}
