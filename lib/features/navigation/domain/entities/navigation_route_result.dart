import 'package:equatable/equatable.dart';

import '../../../../core/utils/json_fields.dart';
import '../../data/remote/navigation_constants.dart';

class NavigationRouteResult extends Equatable {
  const NavigationRouteResult({
    required this.startLocation,
    required this.targetDestination,
    required this.destinationId,
    required this.estimatedDistanceMeters,
    required this.totalSteps,
    required this.voiceInstructions,
  });

  factory NavigationRouteResult.fromJson(Map<String, dynamic> json) =>
      NavigationRouteResult(
        startLocation: requiredField<String>(
          json,
          NavigationConstants.startLocationKey,
        ),
        targetDestination: requiredField<String>(
          json,
          NavigationConstants.targetDestinationKey,
        ),
        destinationId: requiredField<String>(
          json,
          NavigationConstants.destinationIdKey,
        ),
        estimatedDistanceMeters: requiredNumber(
          json,
          NavigationConstants.estimatedDistanceMetersKey,
        ),
        totalSteps: requiredField<num>(
          json,
          NavigationConstants.totalStepsKey,
        ).toInt(),
        voiceInstructions: requiredStrings(
          json,
          NavigationConstants.voiceInstructionsKey,
        ),
      );

  final String startLocation;
  final String targetDestination;
  final String destinationId;
  final double estimatedDistanceMeters;
  final int totalSteps;
  final List<String> voiceInstructions;

  @override
  List<Object?> get props => [
    startLocation,
    targetDestination,
    destinationId,
    estimatedDistanceMeters,
    totalSteps,
    voiceInstructions,
  ];
}
