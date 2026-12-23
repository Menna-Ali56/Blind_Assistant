import '../../../object_detection/domain/entities/detected_object.dart';
import '../entities/near_rules.dart';

/// Tells if a big box is really a close obstacle and not a small thing
/// that is held near the camera
class LooksNear {
  const LooksNear(this.rules);

  final NearRules rules;

  bool call(DetectedObject object, List<DetectedObject> found) {
    if (!rules.lowLabels.contains(object.labelId)) return true;
    if (object.bottom < rules.floorEdge) return false;
    if (object.top < rules.topEdge) return false;
    return !found.any((other) => _isSmallThing(other, object));
  }

  bool _isSmallThing(DetectedObject other, DetectedObject object) =>
      rules.smallLabels.contains(other.labelId) &&
      other.overlapWith(object) >= rules.sameOverlap;
}
