import '../../../../core/cubit/base_cubit.dart';
import '../../domain/entities/navigation_destination.dart';
import '../../flow/navigation_event.dart';
import '../../flow/navigation_machine.dart';
import '../../flow/navigation_state.dart';
import '../navigation_effect_runner.dart';

/// Drives indoor navigation transitions and delegates side effects
class NavigationCubit extends BaseCubit<NavigationState> {
  NavigationCubit({
    required this.runner,
    this.machine = const NavigationMachine(),
  }) : super(const NavigationIdle());

  final NavigationEffectRunner runner;
  final NavigationMachine machine;

  void start() => _dispatch(const NavigationStarted());

  void chooseDestination(NavigationDestination destination) =>
      _dispatch(DestinationChosen(destination));

  void startPointFound(String qrCode) => _dispatch(StartPointFound(qrCode));

  void next() => _dispatch(const NextStepRequested());

  void previous() => _dispatch(const PreviousStepRequested());

  void repeat() => _dispatch(const RepeatStepRequested());

  void back() => _dispatch(const BackRequested());

  void retry() => _dispatch(const RetryRequested());

  void cancel() => _dispatch(const CancelRequested());

  void _dispatch(NavigationEvent event) {
    if (isClosed) return;
    final transition = machine.reduce(state, event);
    if (transition.state != state) safeEmit(transition.state);
    if (transition.effects.isNotEmpty) {
      runner.run(transition.effects, _dispatch);
    }
  }

  @override
  Future<void> close() {
    runner.dispose();
    return super.close();
  }
}
