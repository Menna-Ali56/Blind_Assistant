import 'navigation_effect.dart';
import 'navigation_event.dart';
import 'navigation_failure_stage.dart';
import 'navigation_phrase.dart';
import 'navigation_state.dart';
import 'navigation_transition.dart';

/// Pure transition helpers for failed retry states
class NavigationRetryReducer {
  const NavigationRetryReducer();

  NavigationTransition startDestinations() =>
      const NavigationTransition(NavigationLoadingDestinations(), [
        LoadDestinationsEffect(),
        SpeakEffect(NavigationPhrase.loadingDestinations),
      ]);

  NavigationTransition onFailed(NavigationFailed state, NavigationEvent event) {
    if (event is! RetryRequested) return NavigationTransition(state);
    return switch (state.stage) {
      NavigationFailureStage.destinations => startDestinations(),
      NavigationFailureStage.start => _retryStart(state),
      NavigationFailureStage.route => _retryRoute(state),
    };
  }

  NavigationTransition _retryStart(NavigationFailed state) {
    final destination = state.destination;
    if (destination == null) return startDestinations();
    return NavigationTransition(
      NavigationAwaitingStart(
        destination: destination,
        destinations: state.destinations,
      ),
      const [SpeakEffect(NavigationPhrase.askStart)],
    );
  }

  NavigationTransition _retryRoute(NavigationFailed state) {
    final destination = state.destination;
    final qrCode = state.qrCode;
    if (destination == null || qrCode == null) return startDestinations();
    return NavigationTransition(
      NavigationLoadingRoute(
        destination: destination,
        qrCode: qrCode,
        destinations: state.destinations,
      ),
      [
        LoadRouteEffect(qrCode: qrCode, destinationId: destination.id),
        const SpeakEffect(NavigationPhrase.loadingRoute),
      ],
    );
  }
}
