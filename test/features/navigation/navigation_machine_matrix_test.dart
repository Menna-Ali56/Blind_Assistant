import 'package:baseer/core/errors/failures/network_failure.dart';
import 'package:baseer/features/navigation/flow/navigation_event.dart';
import 'package:baseer/features/navigation/flow/navigation_failure_stage.dart';
import 'package:baseer/features/navigation/flow/navigation_machine.dart';
import 'package:baseer/features/navigation/flow/navigation_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'navigation_test_fixtures.dart';

void main() {
  const machine = NavigationMachine();
  final destinations = NavigationTestFixtures.destinations();
  final destination = destinations.first;
  final routeOutcome = NavigationTestFixtures.routeOutcome();
  const failure = NetworkFailure();
  final states = <NavigationState>[
    const NavigationIdle(),
    const NavigationLoadingDestinations(),
    NavigationSelecting(destinations: destinations, isFromCache: false),
    NavigationAwaitingStart(
      destination: destination,
      destinations: destinations,
    ),
    NavigationLoadingRoute(
      destination: destination,
      qrCode: NavigationTestFixtures.sampleQrCode,
    ),
    NavigationGuiding(outcome: routeOutcome, stepIndex: 0, reminders: 0),
    NavigationArrived(route: routeOutcome.route),
    const NavigationFailed(
      failure: failure,
      stage: NavigationFailureStage.destinations,
    ),
  ];
  final events = <NavigationEvent>[
    const NavigationStarted(),
    DestinationsLoaded(destinations: destinations, isFromCache: false),
    const DestinationsFailed(failure),
    DestinationChosen(destination),
    const StartPointFound(NavigationTestFixtures.sampleQrCode),
    RouteLoaded(routeOutcome),
    const RouteFailed(failure),
    const NextStepRequested(),
    const PreviousStepRequested(),
    const RepeatStepRequested(),
    const ReminderElapsed(),
    const RetryRequested(),
    const BackRequested(),
    const CancelRequested(),
  ];

  test('every state and event pair is safe and unlisted pairs are ignored', () {
    final listed = <(Type, Type)>{
      (NavigationIdle, NavigationStarted),
      (NavigationLoadingDestinations, DestinationsLoaded),
      (NavigationLoadingDestinations, DestinationsFailed),
      (NavigationSelecting, DestinationChosen),
      (NavigationAwaitingStart, StartPointFound),
      (NavigationAwaitingStart, BackRequested),
      (NavigationLoadingRoute, RouteLoaded),
      (NavigationLoadingRoute, RouteFailed),
      (NavigationGuiding, NextStepRequested),
      (NavigationGuiding, PreviousStepRequested),
      (NavigationGuiding, RepeatStepRequested),
      (NavigationGuiding, ReminderElapsed),
      (NavigationFailed, RetryRequested),
      (NavigationArrived, NavigationStarted),
    };
    for (final state in states) {
      for (final event in events) {
        final result = machine.reduce(state, event);
        final isCancel = event is CancelRequested && state is! NavigationIdle;
        final isListed = listed.contains((
          state.runtimeType,
          event.runtimeType,
        ));
        if (!isCancel && !isListed) {
          expect(result.state, state);
          expect(result.effects, isEmpty);
        }
      }
    }
  });
}
