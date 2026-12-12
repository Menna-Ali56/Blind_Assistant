import 'package:equatable/equatable.dart';

import '../../../object_detection/domain/entities/object_mention.dart';
import 'warning_level.dart';

/// One warning about one obstacle with its side and how big it looks
class ObstacleWarning extends Equatable {
  const ObstacleWarning({
    required this.labelId,
    required this.side,
    required this.level,
    required this.size,
  });

  final int labelId;
  final ObjectSide side;
  final WarningLevel level;

  /// Box height from 0 to 1 used as a rough nearness sign only
  final double size;

  bool sameObject(ObstacleWarning other) =>
      labelId == other.labelId && side == other.side;

  @override
  List<Object?> get props => [labelId, side, level, size];
}
