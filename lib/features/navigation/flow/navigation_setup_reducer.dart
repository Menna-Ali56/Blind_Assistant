import '../../../core/errors/failures/api_failure.dart';
import 'navigation_effect.dart';
import 'navigation_event.dart';
import 'navigation_failure_stage.dart';
import 'navigation_flow_settings.dart';
import 'navigation_phrase.dart';
import 'navigation_state.dart';
import 'navigation_transition.dart';

/// Pure transition helpers for destination selection and start point states
class NavigationSetupReducer {
  const NavigationSetupReducer();

  NavigationTransition onLoadingDestinations(
    NavigationLoadingDestinations state,
    NavigationEvent event,
  ) {
    if (event is DestinationsLoaded) return _destinationsLoaded(event);
    if (event is DestinationsFailed) {
      return NavigationTransition(
        NavigationFailed(
          failure: event.failure,
          stage: NavigationFailureStage.destinations,
        ),
      );
    }
    return NavigationTransition(state);
  }

  NavigationTransition onSelecting(
    NavigationSelecting state,
    NavigationEvent event,
  ) => event is DestinationChosen
      ? NavigationTransition(
          NavigationAwaitingStart(
            destination: event.destination,
            destinations: state.destinations,
          ),
          const [SpeakEffect(NavigationPhrase.askStart)],
        )
      : NavigationTransition(state);

  NavigationTransition onAwaitingStart(
    NavigationAwaitingStart state,
    NavigationEvent event,
  ) {
    if (event is StartPointFound) {
      return NavigationTransition(
        NavigationLoadingRoute(
          destination: state.destination,
          qrCode: event.qrCode,
          destinations: state.destinations,
        ),
        [
          LoadRouteEffect(
            qrCode: event.qrCode,
            destinationId: state.destination.id,
          ),
          const SpeakEffect(NavigationPhrase.loadingRoute),
        ],
      );
    }
    if (event is BackRequested) {
      return NavigationTransition(
        NavigationSelecting(
          destinations: state.destinations,
          isFromCache: false,
        ),
      );
    }
    return NavigationTransition(state);
  }

  NavigationTransition _destinationsLoaded(DestinationsLoaded event) {
    if (event.destinations.isEmpty) {
      return NavigationTransition(
        NavigationFailed(
          failure: ApiFailure.fromCode(NavigationFlowSettings.notFoundCode),
          stage: NavigationFailureStage.destinations,
        ),
        const [SpeakEffect(NavigationPhrase.noDestinations)],
      );
    }
    return NavigationTransition(
      NavigationSelecting(
        destinations: event.destinations,
        isFromCache: event.isFromCache,
      ),
      [
        const SpeakEffect(NavigationPhrase.chooseDestination),
        if (event.isFromCache) const SpeakEffect(NavigationPhrase.savedRoute),
      ],
    );
  }
}
