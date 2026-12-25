import 'package:equatable/equatable.dart';

import 'walk_point.dart';

/// Where the phone thinks it is and how sure it is
class WalkPosition extends Equatable {
  const WalkPosition({required this.point, required this.accuracyMeters});

  final WalkPoint point;
  final double accuracyMeters;

  @override
  List<Object?> get props => [point, accuracyMeters];
}
