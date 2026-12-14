import 'package:equatable/equatable.dart';

import '../../../core/errors/failures/failure.dart';
import '../contracts/route_outcome.dart';
import '../domain/entities/navigation_destination.dart';

sealed class NavigationEvent extends Equatable {
  const NavigationEvent();

  @override
  bool get stringify => true;

  @override
  List<Object?> get props => const [];
}

final class NavigationStarted extends NavigationEvent {
  const NavigationStarted();
}

final class DestinationsLoaded extends NavigationEvent {
  const DestinationsLoaded({
    required this.destinations,
    required this.isFromCache,
  });

  final List<NavigationDestination> destinations;
  final bool isFromCache;

  @override
  List<Object?> get props => [destinations, isFromCache];
}

final class DestinationsFailed extends NavigationEvent {
  const DestinationsFailed(this.failure);
  final Failure failure;
  @override
  List<Object?> get props => [failure];
}

final class DestinationChosen extends NavigationEvent {
  const DestinationChosen(this.destination);
  final NavigationDestination destination;
  @override
  List<Object?> get props => [destination];
}

final class StartPointFound extends NavigationEvent {
  const StartPointFound(this.qrCode);
  final String qrCode;
  @override
  List<Object?> get props => [qrCode];
}

final class RouteLoaded extends NavigationEvent {
  const RouteLoaded(this.outcome);
  final RouteOutcome outcome;
  @override
  List<Object?> get props => [outcome];
}

final class RouteFailed extends NavigationEvent {
  const RouteFailed(this.failure);
  final Failure failure;
  @override
  List<Object?> get props => [failure];
}

final class NextStepRequested extends NavigationEvent {
  const NextStepRequested();
}

final class PreviousStepRequested extends NavigationEvent {
  const PreviousStepRequested();
}

final class RepeatStepRequested extends NavigationEvent {
  const RepeatStepRequested();
}

final class ReminderElapsed extends NavigationEvent {
  const ReminderElapsed();
}

final class RetryRequested extends NavigationEvent {
  const RetryRequested();
}

final class BackRequested extends NavigationEvent {
  const BackRequested();
}

final class CancelRequested extends NavigationEvent {
  const CancelRequested();
}
