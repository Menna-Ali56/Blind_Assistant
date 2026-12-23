import '../../../object_detection/domain/entities/detected_object.dart';
import '../entities/obstacle_warning.dart';
import 'rate_obstacle.dart';

/// Rates everything in one frame and puts the most urgent first
/// Ties go to the bigger box because it is likely closer
class PickWarning {
  const PickWarning(this.rate);

  final RateObstacle rate;

  ObstacleWarning? call(List<DetectedObject> found) => all(found).firstOrNull;

  List<ObstacleWarning> all(List<DetectedObject> found) =>
      [for (final object in found) ?rate(object, found)]..sort(_byUrgency);

  int _byUrgency(ObstacleWarning a, ObstacleWarning b) {
    final byLevel = b.level.index.compareTo(a.level.index);
    return byLevel != 0 ? byLevel : b.size.compareTo(a.size);
  }
}
