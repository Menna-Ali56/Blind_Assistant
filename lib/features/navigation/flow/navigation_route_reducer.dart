import '../../../core/errors/failures/api_failure.dart';
import '../../../core/errors/failures/failure.dart';
import '../contracts/navigation_source.dart';
import '../contracts/route_outcome.dart';
import '../domain/entities/navigation_route_result.dart';
import 'navigation_effect.dart';
import 'navigation_failure_stage.dart';
import 'navigation_flow_settings.dart';
import 'navigation_phrase.dart';
import 'navigation_state.dart';
import 'navigation_transition.dart';

/// Pure transition helpers for route loading results
class NavigationRouteReducer {
  const NavigationRouteReducer();

  NavigationTransition onRouteLoaded(
    NavigationLoadingRoute state,
    RouteOutcome outcome,
  ) {
    final instructions = outcome.route.voiceInstructions;
    if (instructions.isEmpty) return _emptyRouteFailure(state);
    final isCached = outcome.source == NavigationSource.cache;
    return NavigationTransition(
      NavigationGuiding(outcome: outcome, stepIndex: 0, reminders: 0),
      [
        _introEffect(outcome.route),
        if (isCached) const SpeakEffect(NavigationPhrase.savedRoute),
        if (isCached && outcome.isStale)
          const SpeakEffect(NavigationPhrase.savedRouteOld),
        stepEffect(instructions, 0),
        const ScheduleReminderEffect(),
      ],
    );
  }

  NavigationTransition onRouteFailed(
    NavigationLoadingRoute state,
    Failure failure,
  ) => NavigationTransition(
    NavigationFailed(
      failure: failure,
      stage: _stageFor(failure),
      destination: state.destination,
      qrCode: state.qrCode,
      destinations: state.destinations,
    ),
  );

  SpeakEffect stepEffect(List<String> instructions, int index) => SpeakEffect(
    NavigationPhrase.step,
    params: {
      NavigationFlowSettings.indexParam: (index + 1).toString(),
      NavigationFlowSettings.totalParam: '${instructions.length}',
      NavigationFlowSettings.instructionParam: instructions[index],
    },
  );

  NavigationTransition _emptyRouteFailure(NavigationLoadingRoute state) =>
      NavigationTransition(
        NavigationFailed(
          failure: ApiFailure.fromCode(NavigationFlowSettings.routeFailedCode),
          stage: NavigationFailureStage.route,
          destination: state.destination,
          qrCode: state.qrCode,
          destinations: state.destinations,
        ),
      );

  NavigationFailureStage _stageFor(Failure failure) {
    final key = failure.messageKey;
    if (key == NavigationFlowSettings.qrInvalidKey ||
        key == NavigationFlowSettings.qrNotFoundKey) {
      return NavigationFailureStage.start;
    }
    if (key == NavigationFlowSettings.destinationNotFoundKey) {
      return NavigationFailureStage.destinations;
    }
    return NavigationFailureStage.route;
  }

  SpeakEffect _introEffect(NavigationRouteResult route) => SpeakEffect(
    NavigationPhrase.routeIntro,
    params: {
      NavigationFlowSettings.destinationParam: route.targetDestination,
      NavigationFlowSettings.startParam: route.startLocation,
      NavigationFlowSettings.metersParam:
          '${route.estimatedDistanceMeters.round()}',
      NavigationFlowSettings.stepsParam: '${route.voiceInstructions.length}',
    },
  );
}
