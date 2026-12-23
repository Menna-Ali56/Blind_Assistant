import '../../../object_detection/domain/entities/detected_object.dart';
import '../entities/obstacle_warning.dart';
import 'rate_obstacle.dart';

/// Keeps only the most urgent obstacle in one frame
/// Ties go to the bigger box because it is likely closer
class PickWarning {
  const PickWarning(this.rate);

  final RateObstacle rate;

  ObstacleWarning? call(List<DetectedObject> found) {
    ObstacleWarning? best;
    for (final object in found) {
      final warning = rate(object, found);
      if (warning == null) continue;
      if (best == null || _beats(warning, best)) best = warning;
    }
    return best;
  }

  bool _beats(ObstacleWarning next, ObstacleWarning best) {
    if (next.level.isAbove(best.level)) return true;
    return next.level == best.level && next.size > best.size;
  }
}
