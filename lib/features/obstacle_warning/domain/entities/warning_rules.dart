import 'near_rules.dart';
import 'warning_level.dart';

/// Numbers that turn a box into a level
/// Path edges and sizes are parts of the photo from 0 to 1
class WarningRules {
  const WarningRules({
    required this.labels,
    required this.minScore,
    required this.pathLeft,
    required this.pathRight,
    required this.infoSize,
    required this.cautionSize,
    required this.dangerSize,
    required this.sideLevel,
    required this.near,
  });

  final Set<int> labels;
  final double minScore;
  final double pathLeft;
  final double pathRight;
  final double infoSize;
  final double cautionSize;
  final double dangerSize;

  /// Highest level for objects outside the walking path
  final WarningLevel sideLevel;

  /// A box that breaks these is never a danger
  final NearRules near;
}
