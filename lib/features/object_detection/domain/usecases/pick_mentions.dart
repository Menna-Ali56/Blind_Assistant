import '../entities/detected_object.dart';
import '../entities/object_mention.dart';

/// Keeps the strongest box of each kind and says where it is
class PickMentions {
  const PickMentions({
    required this.maxMentions,
    required this.sureScore,
    required this.leftEdge,
    required this.rightEdge,
  });

  final int maxMentions;
  final double sureScore;
  final double leftEdge;
  final double rightEdge;

  List<ObjectMention> call(List<DetectedObject> found) {
    final sorted = [...found]..sort((a, b) => b.score.compareTo(a.score));
    final seen = <int>{};
    final picked = <ObjectMention>[];
    for (final object in sorted) {
      if (picked.length == maxMentions) break;
      if (!seen.add(object.labelId)) continue;
      picked.add(
        ObjectMention(
          labelId: object.labelId,
          side: _sideOf(object.centerX),
          sure: object.score >= sureScore,
        ),
      );
    }
    return List.unmodifiable(picked);
  }

  ObjectSide _sideOf(double centerX) {
    if (centerX < leftEdge) return ObjectSide.left;
    if (centerX > rightEdge) return ObjectSide.right;
    return ObjectSide.ahead;
  }
}
