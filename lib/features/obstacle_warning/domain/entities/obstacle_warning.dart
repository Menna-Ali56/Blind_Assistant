import 'package:equatable/equatable.dart';

import '../../../object_detection/domain/entities/detected_object.dart';
import '../../../object_detection/domain/entities/object_mention.dart';
import 'warning_level.dart';

/// One warning about one obstacle with its side and how big it looks
class ObstacleWarning extends Equatable {
  const ObstacleWarning({
    required this.box,
    required this.side,
    required this.level,
  });

  final DetectedObject box;
  final ObjectSide side;
  final WarningLevel level;

  int get labelId => box.labelId;

  /// Box height from 0 to 1 used as a rough nearness sign only
  double get size => box.bottom - box.top;

  @override
  List<Object?> get props => [box, side, level];
}
