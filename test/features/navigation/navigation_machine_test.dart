import 'package:baseer/core/errors/failures/network_failure.dart';
import 'package:baseer/features/navigation/flow/navigation_effect.dart';
import 'package:baseer/features/navigation/flow/navigation_event.dart';
import 'package:baseer/features/navigation/flow/navigation_failure_stage.dart';
import 'package:baseer/features/navigation/flow/navigation_machine.dart';
import 'package:baseer/features/navigation/flow/navigation_phrase.dart';
import 'package:baseer/features/navigation/flow/navigation_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'navigation_test_fixtures.dart';

void main() {
  const machine = NavigationMachine();
  final destinations = NavigationTestFixtures.destinations();
  final destination = destinations.first;

  test('start and destinationsLoaded emit expected states and phrases', () {
    final started = machine.reduce(
      const NavigationIdle(),
      const NavigationStarted(),
    );
    expect(started.state, const NavigationLoadingDestinations());
    expect(started.effects, const [
      LoadDestinationsEffect(),
      SpeakEffect(NavigationPhrase.loadingDestinations),
    ]);

    final cached = machine.reduce(
      const NavigationLoadingDestinations(),
      DestinationsLoaded(destinations: destinations, isFromCache: true),
    );
    expect(
      cached.state,
      NavigationSelecting(destinations: destinations, isFromCache: true),
    );
    expect(cached.effects, const [
      SpeakEffect(NavigationPhrase.chooseDestination),
      SpeakEffect(NavigationPhrase.savedRoute),
    ]);

    final empty = machine.reduce(
      const NavigationLoadingDestinations(),
      const DestinationsLoaded(destinations: [], isFromCache: false),
    );
    expect(
      (empty.state as NavigationFailed).stage,
      NavigationFailureStage.destinations,
    );
    expect(empty.effects, const [SpeakEffect(NavigationPhrase.noDestinations)]);
  });

  test('back cancel and retry transitions match each failure stage', () {
    final awaiting = NavigationAwaitingStart(
      destination: destination,
      destinations: destinations,
    );
    expect(
      machine.reduce(awaiting, const BackRequested()).state,
      NavigationSelecting(destinations: destinations, isFromCache: false),
    );
    final cancelled = machine.reduce(awaiting, const CancelRequested());
    expect(cancelled.state, const NavigationIdle());
    expect(cancelled.effects, const [
      CancelSpeechEffect(),
      CancelReminderEffect(),
      SpeakEffect(NavigationPhrase.cancelled),
    ]);

    final retryStart = machine.reduce(
      NavigationFailed(
        failure: const NetworkFailure(),
        stage: NavigationFailureStage.start,
        destination: destination,
        destinations: destinations,
      ),
      const RetryRequested(),
    );
    expect(retryStart.state, awaiting);

    final retryRoute = machine.reduce(
      NavigationFailed(
        failure: const NetworkFailure(),
        stage: NavigationFailureStage.route,
        destination: destination,
        qrCode: NavigationTestFixtures.sampleQrCode,
      ),
      const RetryRequested(),
    );
    expect(
      retryRoute.state,
      NavigationLoadingRoute(
        destination: destination,
        qrCode: NavigationTestFixtures.sampleQrCode,
      ),
    );
  });
}
