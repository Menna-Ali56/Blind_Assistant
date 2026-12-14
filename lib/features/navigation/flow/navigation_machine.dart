import 'navigation_effect.dart';
import 'navigation_event.dart';
import 'navigation_phrase.dart';
import 'navigation_retry_reducer.dart';
import 'navigation_route_reducer.dart';
import 'navigation_setup_reducer.dart';
import 'navigation_state.dart';
import 'navigation_step_reducer.dart';
import 'navigation_transition.dart';

/// Pure state machine for turn by turn indoor navigation
class NavigationMachine {
  const NavigationMachine({
    this.setup = const NavigationSetupReducer(),
    this.steps = const NavigationStepReducer(),
    this.routes = const NavigationRouteReducer(),
    this.retries = const NavigationRetryReducer(),
  });

  final NavigationSetupReducer setup;
  final NavigationStepReducer steps;
  final NavigationRouteReducer routes;
  final NavigationRetryReducer retries;

  NavigationTransition reduce(NavigationState state, NavigationEvent event) {
    if (event is CancelRequested && state is! NavigationIdle) {
      return const NavigationTransition(NavigationIdle(), [
        CancelSpeechEffect(),
        CancelReminderEffect(),
        SpeakEffect(NavigationPhrase.cancelled),
      ]);
    }
    return switch (state) {
      NavigationIdle() => _onStartable(state, event),
      NavigationLoadingDestinations() => setup.onLoadingDestinations(
        state,
        event,
      ),
      NavigationSelecting() => setup.onSelecting(state, event),
      NavigationAwaitingStart() => setup.onAwaitingStart(state, event),
      NavigationLoadingRoute() => _onLoadingRoute(state, event),
      NavigationGuiding() => steps.onGuiding(state, event),
      NavigationArrived() => _onStartable(state, event),
      NavigationFailed() => retries.onFailed(state, event),
    };
  }

  NavigationTransition _onStartable(
    NavigationState state,
    NavigationEvent event,
  ) => event is NavigationStarted
      ? retries.startDestinations()
      : NavigationTransition(state);

  NavigationTransition _onLoadingRoute(
    NavigationLoadingRoute state,
    NavigationEvent event,
  ) {
    if (event is RouteLoaded) return routes.onRouteLoaded(state, event.outcome);
    if (event is RouteFailed) return routes.onRouteFailed(state, event.failure);
    return NavigationTransition(state);
  }
}
