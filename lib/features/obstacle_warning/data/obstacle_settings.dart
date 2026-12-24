import '../../../core/output/output.dart';
import '../domain/entities/near_rules.dart';
import '../domain/entities/repeat_rules.dart';
import '../domain/entities/warning_level.dart';
import '../domain/entities/warning_rules.dart';

/// Start values to tune in the Phase 6 walking test
abstract final class ObstacleSettings {
  /// COCO ids for person bicycle car motorcycle bus truck fire hydrant
  /// stop sign parking meter bench dog chair sofa plant pot table
  static const Set<int> obstacleLabels = {
    0,
    1,
    2,
    3,
    5,
    7,
    10,
    11,
    12,
    13,
    16,
    56,
    57,
    58,
    60,
  };

  /// Fire hydrant bench dog chair sofa plant pot table
  static const Set<int> lowLabels = {10, 13, 16, 56, 57, 58, 60};

  /// Ball, bottle to bowl, food, mouse to phone, book to toothbrush
  static const Set<int> smallLabels = {
    32,
    ...{39, 40, 41, 42, 43, 44, 45},
    ...{46, 47, 48, 49, 50, 51, 52, 53, 54, 55},
    ...{64, 65, 66, 67},
    ...{73, 74, 75, 76, 77, 78, 79},
  };

  static const NearRules near = NearRules(
    lowLabels: lowLabels,
    smallLabels: smallLabels,
    floorEdge: 0.85,
    topEdge: 0.1,
    sameOverlap: 0.5,
  );

  static const WarningRules rules = WarningRules(
    labels: obstacleLabels,
    minScore: 0.5,
    pathLeft: 0.3,
    pathRight: 0.7,
    infoSize: 0.2,
    cautionSize: 0.35,
    dangerSize: 0.55,
    sideLevel: WarningLevel.info,
    near: near,
  );

  /// Longest wait for the words of danger before the warnings start
  static const Duration readyLimit = Duration(seconds: 5);

  static const Duration forgetAfter = Duration(seconds: 20);
  static const Duration stepTime = Duration(milliseconds: 1500);
  static const Duration retryAfter = Duration(seconds: 6);

  static const RepeatRules repeat = RepeatRules(
    confirmFrames: 2,
    dangerConfirmFrames: 1,
    closerStep: 0.1,
    fartherFrames: 5,
    forgetAfter: forgetAfter,
    sameOverlap: 0.3,
    stepAside: 0.35,
    stepTime: stepTime,
    retryAfter: retryAfter,
  );

  /// Warnings older than this are dropped because they are no longer true
  static const Duration staleAfter = Duration(milliseconds: 1500);

  static const String ownerId = 'obstacle_warning';

  /// Levels whose sentences are made ready before walking starts
  static const List<WarningLevel> preparedLevels = [
    WarningLevel.danger,
    WarningLevel.caution,
  ];

  static const Map<WarningLevel, OutputPriority> priorities = {
    WarningLevel.info: OutputPriority.normal,
    WarningLevel.caution: OutputPriority.high,
    WarningLevel.danger: OutputPriority.critical,
  };

  static const Map<WarningLevel, OutputHaptic> haptics = {
    WarningLevel.info: OutputHaptic.light,
    WarningLevel.caution: OutputHaptic.heavy,
    WarningLevel.danger: OutputHaptic.heavy,
  };
}
