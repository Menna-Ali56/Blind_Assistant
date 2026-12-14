import 'navigation_effect.dart';
import 'navigation_event.dart';
import 'navigation_flow_settings.dart';
import 'navigation_phrase.dart';
import 'navigation_reminder_reducer.dart';
import 'navigation_route_reducer.dart';
import 'navigation_state.dart';
import 'navigation_transition.dart';

/// Pure transition helpers for turn by turn guiding state
class NavigationStepReducer {
  const NavigationStepReducer({
    this.routeReducer = const NavigationRouteReducer(),
    this.reminderReducer = const NavigationReminderReducer(),
  });

  final NavigationRouteReducer routeReducer;
  final NavigationReminderReducer reminderReducer;

  NavigationTransition onGuiding(
    NavigationGuiding state,
    NavigationEvent event,
  ) => switch (event) {
    NextStepRequested() => _onNext(state),
    PreviousStepRequested() => _onPrevious(state),
    RepeatStepRequested() => _onRepeat(state),
    ReminderElapsed() => reminderReducer.onReminder(state),
    NavigationStarted() ||
    DestinationsLoaded() ||
    DestinationsFailed() ||
    DestinationChosen() ||
    StartPointFound() ||
    RouteLoaded() ||
    RouteFailed() ||
    RetryRequested() ||
    BackRequested() ||
    CancelRequested() => NavigationTransition(state),
  };

  NavigationTransition _onRepeat(NavigationGuiding state) =>
      NavigationTransition(state, [
        routeReducer.stepEffect(
          state.outcome.route.voiceInstructions,
          state.stepIndex,
        ),
        const ScheduleReminderEffect(),
      ]);

  NavigationTransition _onNext(NavigationGuiding state) {
    final nextIndex = state.stepIndex + 1;
    if (nextIndex >= state.outcome.route.voiceInstructions.length) {
      return _arrive(state);
    }
    return _moveToStep(state, nextIndex);
  }

  NavigationTransition _arrive(NavigationGuiding state) =>
      NavigationTransition(NavigationArrived(route: state.outcome.route), [
        SpeakEffect(
          NavigationPhrase.arrived,
          params: {
            NavigationFlowSettings.destinationParam:
                state.outcome.route.targetDestination,
          },
        ),
        const CancelReminderEffect(),
      ]);

  NavigationTransition _onPrevious(NavigationGuiding state) {
    if (state.stepIndex == 0) {
      return NavigationTransition(state, const [
        SpeakEffect(NavigationPhrase.firstStepNotice),
      ]);
    }
    return _moveToStep(state, state.stepIndex - 1);
  }

  NavigationTransition _moveToStep(NavigationGuiding state, int targetIndex) =>
      NavigationTransition(
        NavigationGuiding(
          outcome: state.outcome,
          stepIndex: targetIndex,
          reminders: 0,
        ),
        [
          routeReducer.stepEffect(
            state.outcome.route.voiceInstructions,
            targetIndex,
          ),
          const ScheduleReminderEffect(),
        ],
      );
}
