import 'package:baseer/core/errors/failures/api_failure.dart';
import 'package:baseer/core/errors/failures/network_failure.dart';
import 'package:baseer/core/errors/failures/retry_hint.dart';
import 'package:baseer/features/navigation/contracts/navigation_source.dart';
import 'package:baseer/features/navigation/domain/entities/navigation_route_result.dart';
import 'package:baseer/features/navigation/flow/navigation_effect.dart';
import 'package:baseer/features/navigation/flow/navigation_event.dart';
import 'package:baseer/features/navigation/flow/navigation_failure_stage.dart';
import 'package:baseer/features/navigation/flow/navigation_flow_settings.dart';
import 'package:baseer/features/navigation/flow/navigation_machine.dart';
import 'package:baseer/features/navigation/flow/navigation_phrase.dart';
import 'package:baseer/features/navigation/flow/navigation_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'navigation_test_fixtures.dart';

void main() {
  const machine = NavigationMachine();
  final destination = NavigationTestFixtures.destinations().first;
  final loading = NavigationLoadingRoute(
    destination: destination,
    qrCode: NavigationTestFixtures.sampleQrCode,
  );

  test('routeLoaded emits intro cache notices first step and reminder', () {
    final outcome = NavigationTestFixtures.routeOutcome(
      source: NavigationSource.cache,
      savedAt: NavigationTestFixtures.staleTime,
      isStale: true,
    );
    final result = machine.reduce(loading, RouteLoaded(outcome));
    expect(
      result.state,
      NavigationGuiding(outcome: outcome, stepIndex: 0, reminders: 0),
    );
    final phrases = result.effects
        .whereType<SpeakEffect>()
        .map((effect) => effect.phrase)
        .toList();
    expect(phrases, const [
      NavigationPhrase.routeIntro,
      NavigationPhrase.savedRoute,
      NavigationPhrase.savedRouteOld,
      NavigationPhrase.step,
    ]);
    expect(result.effects.last, const ScheduleReminderEffect());
  });

  test('routeLoaded with empty instructions fails at route stage', () {
    final route = NavigationTestFixtures.route();
    final empty = NavigationRouteResult(
      startLocation: route.startLocation,
      targetDestination: route.targetDestination,
      destinationId: route.destinationId,
      estimatedDistanceMeters: route.estimatedDistanceMeters,
      totalSteps: 0,
      voiceInstructions: const [],
    );
    final outcome = NavigationTestFixtures.routeOutcome(customRoute: empty);
    final result = machine.reduce(loading, RouteLoaded(outcome));
    expect(
      (result.state as NavigationFailed).stage,
      NavigationFailureStage.route,
    );
  });

  test('routeFailed maps error codes to the right retry stage', () {
    ApiFailure apiError(String key) =>
        ApiFailure(errorCode: key, messageKey: key, retryHint: RetryHint.none);
    final qr = machine.reduce(
      loading,
      RouteFailed(apiError(NavigationFlowSettings.qrInvalidKey)),
    );
    expect((qr.state as NavigationFailed).stage, NavigationFailureStage.start);
    final dest = machine.reduce(
      loading,
      RouteFailed(apiError(NavigationFlowSettings.destinationNotFoundKey)),
    );
    expect(
      (dest.state as NavigationFailed).stage,
      NavigationFailureStage.destinations,
    );
    final net = machine.reduce(loading, const RouteFailed(NetworkFailure()));
    expect((net.state as NavigationFailed).stage, NavigationFailureStage.route);
  });
}
