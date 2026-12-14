part of 'navigation_state.dart';

final class NavigationGuiding extends NavigationState {
  const NavigationGuiding({
    required this.outcome,
    required this.stepIndex,
    required this.reminders,
  });

  final RouteOutcome outcome;
  final int stepIndex;
  final int reminders;

  @override
  List<Object?> get props => [outcome, stepIndex, reminders];
}

final class NavigationArrived extends NavigationState {
  const NavigationArrived({required this.route});
  final NavigationRouteResult route;
  @override
  List<Object?> get props => [route];
}

final class NavigationFailed extends NavigationState {
  const NavigationFailed({
    required this.failure,
    required this.stage,
    this.destination,
    this.qrCode,
    this.destinations = const [],
  });

  final Failure failure;
  final NavigationFailureStage stage;
  final NavigationDestination? destination;
  final String? qrCode;
  final List<NavigationDestination> destinations;

  @override
  List<Object?> get props => [
    failure,
    stage,
    destination,
    qrCode,
    destinations,
  ];
}
