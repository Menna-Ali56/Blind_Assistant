import 'package:equatable/equatable.dart';

import '../../../core/utils/json_fields.dart';
import 'walk_point.dart';

/// One answer to a search for a place
class WalkPlace extends Equatable {
  const WalkPlace({required this.name, required this.point});

  factory WalkPlace.fromJson(Map<String, dynamic> json) => WalkPlace(
    name: requiredField<String>(json, _name),
    point: WalkPoint.fromJson(json),
  );

  static const String _name = 'name';

  final String name;
  final WalkPoint point;

  Map<String, Object?> toJson() => {_name: name, ...point.toJson()};

  @override
  List<Object?> get props => [name, point];
}
