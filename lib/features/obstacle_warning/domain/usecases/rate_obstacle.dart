import '../../../object_detection/domain/entities/detected_object.dart';
import '../../../object_detection/domain/entities/object_mention.dart';
import '../entities/obstacle_warning.dart';
import '../entities/warning_level.dart';
import '../entities/warning_rules.dart';
import 'looks_near.dart';

/// Turns one box into a warning using its height as a rough nearness sign
/// Box height is not a real distance so the levels stay rough on purpose
class RateObstacle {
  const RateObstacle(this.rules);

  final WarningRules rules;

  /// [found] is everything seen in the same frame
  ObstacleWarning? call(
    DetectedObject object, [
    List<DetectedObject> found = const [],
  ]) {
    if (!rules.labels.contains(object.labelId)) return null;
    if (object.score < rules.minScore) return null;
    final size = object.bottom - object.top;
    final inPath =
        object.right > rules.pathLeft && object.left < rules.pathRight;
    var level = _levelOf(size);
    if (level == WarningLevel.danger && !LooksNear(rules.near)(object, found)) {
      level = WarningLevel.caution;
    }
    if (!inPath && level.isAbove(rules.sideLevel)) level = rules.sideLevel;
    if (level == WarningLevel.none) return null;
    return ObstacleWarning(
      labelId: object.labelId,
      side: _sideOf(object, inPath),
      level: level,
      size: size,
    );
  }

  WarningLevel _levelOf(double size) {
    if (size >= rules.dangerSize) return WarningLevel.danger;
    if (size >= rules.cautionSize) return WarningLevel.caution;
    if (size >= rules.infoSize) return WarningLevel.info;
    return WarningLevel.none;
  }

  ObjectSide _sideOf(DetectedObject object, bool inPath) {
    if (inPath) return ObjectSide.ahead;
    return object.centerX < rules.pathLeft ? ObjectSide.left : ObjectSide.right;
  }
}
