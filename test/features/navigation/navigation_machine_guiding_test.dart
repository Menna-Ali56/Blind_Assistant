import 'package:baseer/features/navigation/flow/navigation_effect.dart';
import 'package:baseer/features/navigation/flow/navigation_event.dart';
import 'package:baseer/features/navigation/flow/navigation_machine.dart';
import 'package:baseer/features/navigation/flow/navigation_phrase.dart';
import 'package:baseer/features/navigation/flow/navigation_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'navigation_test_fixtures.dart';

void main() {
  const machine = NavigationMachine();
  final outcome = NavigationTestFixtures.routeOutcome();

  test('nextStep advances steps and transitions to arrived on last step', () {
    final first = NavigationGuiding(
      outcome: outcome,
      stepIndex: 0,
      reminders: 1,
    );
    final second = machine.reduce(first, const NextStepRequested());
    expect(
      second.state,
      NavigationGuiding(outcome: outcome, stepIndex: 1, reminders: 0),
    );
    expect(second.effects.last, const ScheduleReminderEffect());

    final last = NavigationGuiding(
      outcome: outcome,
      stepIndex: outcome.route.voiceInstructions.length - 1,
      reminders: 0,
    );
    final arrived = machine.reduce(last, const NextStepRequested());
    expect(arrived.state, NavigationArrived(route: outcome.route));
    expect(arrived.effects.last, const CancelReminderEffect());
  });

  test('previousStep stays at zero with notice and moves back otherwise', () {
    final first = NavigationGuiding(
      outcome: outcome,
      stepIndex: 0,
      reminders: 0,
    );
    final stayed = machine.reduce(first, const PreviousStepRequested());
    expect(stayed.state, first);
    expect(stayed.effects, const [
      SpeakEffect(NavigationPhrase.firstStepNotice),
    ]);

    final second = NavigationGuiding(
      outcome: outcome,
      stepIndex: 1,
      reminders: 0,
    );
    final back = machine.reduce(second, const PreviousStepRequested());
    expect(
      back.state,
      NavigationGuiding(outcome: outcome, stepIndex: 0, reminders: 0),
    );
  });

  test('repeatStep and reminderElapsed count up to max then stop', () {
    final start = NavigationGuiding(
      outcome: outcome,
      stepIndex: 0,
      reminders: 0,
    );
    final repeated = machine.reduce(start, const RepeatStepRequested());
    expect(repeated.state, start);
    expect(repeated.effects.last, const ScheduleReminderEffect());

    final first = machine.reduce(start, const ReminderElapsed());
    expect((first.state as NavigationGuiding).reminders, 1);
    final second = machine.reduce(first.state, const ReminderElapsed());
    expect((second.state as NavigationGuiding).reminders, 2);
    final stopped = machine.reduce(second.state, const ReminderElapsed());
    expect(stopped.effects, const [
      SpeakEffect(NavigationPhrase.waitForStep),
      CancelReminderEffect(),
    ]);
  });
}
