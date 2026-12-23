import '../contracts/walk_positions.dart';
import '../domain/walk_point.dart';
import 'walk_limits.dart';

/// The first position that is sure enough, or null when none comes in [limit]
Future<WalkPoint?> firstGoodPosition(
  WalkPositions positions,
  Duration limit,
) async {
  try {
    final position = await positions
        .watch()
        .firstWhere((p) => p.accuracyMeters <= WalkLimits.maxAccuracyMeters)
        .timeout(limit);
    return position.point;
  } catch (_) {
    // a phone without a position answers with an error or not at all
    return null;
  }
}
