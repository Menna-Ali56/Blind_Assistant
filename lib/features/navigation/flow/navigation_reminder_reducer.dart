import 'navigation_effect.dart';
import 'navigation_flow_settings.dart';
import 'navigation_phrase.dart';
import 'navigation_route_reducer.dart';
import 'navigation_state.dart';
import 'navigation_transition.dart';

/// Pure reminder transitions while guiding
class NavigationReminderReducer {
  const NavigationReminderReducer({
    this.maxReminders = NavigationFlowSettings.maxReminders,
    this.routeReducer = const NavigationRouteReducer(),
  });

  final int maxReminders;
  final NavigationRouteReducer routeReducer;

  NavigationTransition onReminder(NavigationGuiding state) {
    if (state.reminders < maxReminders) return _repeat(state);
    if (state.reminders == maxReminders) return _stop(state);
    return NavigationTransition(state);
  }

  NavigationTransition _repeat(NavigationGuiding state) => NavigationTransition(
    NavigationGuiding(
      outcome: state.outcome,
      stepIndex: state.stepIndex,
      reminders: state.reminders + 1,
    ),
    [
      routeReducer.stepEffect(
        state.outcome.route.voiceInstructions,
        state.stepIndex,
      ),
      const ScheduleReminderEffect(),
    ],
  );

  NavigationTransition _stop(NavigationGuiding state) => NavigationTransition(
    NavigationGuiding(
      outcome: state.outcome,
      stepIndex: state.stepIndex,
      reminders: state.reminders + 1,
    ),
    const [SpeakEffect(NavigationPhrase.waitForStep), CancelReminderEffect()],
  );
}
