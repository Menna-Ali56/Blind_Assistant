import 'dart:async';

import '../../../core/errors/supervisors/error_supervisor.dart';
import '../contracts/navigation_repository.dart';
import '../flow/navigation_effect.dart';
import '../flow/navigation_event.dart';
import '../flow/navigation_flow_settings.dart';
import 'navigation_loader.dart';
import 'navigation_voice.dart';

typedef ReminderTimerFactory = Timer Function(Duration, void Function());

/// Executes side effects emitted by NavigationMachine
class NavigationEffectRunner {
  NavigationEffectRunner({
    required NavigationRepository repository,
    required this.voice,
    required ErrorSupervisor supervisor,
    this.reminderInterval = NavigationFlowSettings.reminderInterval,
    this.createTimer = Timer.new,
  }) : _loader = NavigationLoader(
         repository: repository,
         voice: voice,
         supervisor: supervisor,
       );

  final NavigationVoice voice;
  final Duration reminderInterval;
  final ReminderTimerFactory createTimer;
  final NavigationLoader _loader;

  Timer? _reminderTimer;

  void run(
    List<NavigationEffect> effects,
    void Function(NavigationEvent event) dispatch,
  ) {
    for (final effect in effects) {
      switch (effect) {
        case LoadDestinationsEffect():
          unawaited(_loader.loadDestinations(dispatch));
        case LoadRouteEffect(:final qrCode, :final destinationId):
          unawaited(_loader.loadRoute(qrCode, destinationId, dispatch));
        case SpeakEffect():
          voice.speak(effect);
        case CancelSpeechEffect():
          _loader.invalidate();
          voice.cancel();
        case ScheduleReminderEffect():
          _scheduleReminder(dispatch);
        case CancelReminderEffect():
          _cancelReminder();
      }
    }
  }

  void dispose() {
    _loader.invalidate();
    _cancelReminder();
    voice.cancel();
  }

  void _scheduleReminder(void Function(NavigationEvent event) dispatch) {
    _cancelReminder();
    _reminderTimer = createTimer(
      reminderInterval,
      () => dispatch(const ReminderElapsed()),
    );
  }

  void _cancelReminder() {
    _reminderTimer?.cancel();
    _reminderTimer = null;
  }
}
