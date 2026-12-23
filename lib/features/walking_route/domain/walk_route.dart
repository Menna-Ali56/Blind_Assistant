import 'package:equatable/equatable.dart';

import '../../../core/errors/exceptions/contract_exception.dart';
import '../../../core/utils/json_fields.dart';
import 'walk_place.dart';
import 'walk_point.dart';

/// What to do now and how far to walk after it
class WalkStep extends Equatable {
  const WalkStep({
    required this.instruction,
    required this.meters,
    required this.end,
    required this.source,
    required this.isVerified,
  });

  factory WalkStep.fromJson(Map<String, dynamic> json) => WalkStep(
    instruction: requiredField<String>(json, 'instruction'),
    meters: requiredNumber(json, 'distanceMeters'),
    end: WalkPoint.fromJson(json),
    source: requiredField<String>(json, 'source'),
    isVerified: requiredField<bool>(json, 'verified'),
  );

  final String instruction;
  final double meters;

  /// Where this step ends and the next one begins
  final WalkPoint end;

  /// Who says so, a map is not a promise that the way is safe
  final String source;
  final bool isVerified;

  Map<String, Object?> toJson() => {
    'instruction': instruction,
    'distanceMeters': meters,
    ...end.toJson(),
    'source': source,
    'verified': isVerified,
  };

  @override
  List<Object?> get props => [instruction, meters, end, source, isVerified];
}

class WalkRoute extends Equatable {
  const WalkRoute({
    required this.place,
    required this.steps,
    required this.plannedAt,
  });

  factory WalkRoute.fromJson(
    Map<String, dynamic> json, {
    required WalkPlace place,
    required DateTime plannedAt,
  }) {
    final steps = [
      for (final item in requiredField<List<dynamic>>(json, stepsKey))
        WalkStep.fromJson(asJsonMap(item)),
    ];
    if (steps.isEmpty) throw const ContractException();
    return WalkRoute(place: place, steps: steps, plannedAt: plannedAt);
  }

  static const String stepsKey = 'steps';

  final WalkPlace place;
  final List<WalkStep> steps;
  final DateTime plannedAt;

  double get meters => steps.fold(0, (sum, step) => sum + step.meters);

  @override
  List<Object?> get props => [place, steps, plannedAt];
}
