import '../contracts/navigation_controller.dart';
import '../flow/navigation_state.dart';
import 'cubit/navigation_cubit.dart';

/// Lets the voice assistant steer a [NavigationCubit] and its screen
class NavigationCubitController implements NavigationController {
  NavigationCubitController({
    required this.cubit,
    required this.onScan,
    this.onDestinationsChanged,
  });

  final NavigationCubit cubit;
  final void Function() onScan;
  final void Function()? onDestinationsChanged;

  @override
  NavigationStatus get status => switch (cubit.state) {
    NavigationIdle() => NavigationStatus.idle,
    NavigationLoadingDestinations() ||
    NavigationLoadingRoute() => NavigationStatus.loading,
    NavigationSelecting() => NavigationStatus.selecting,
    NavigationAwaitingStart() => NavigationStatus.awaitingStart,
    NavigationGuiding() => NavigationStatus.guiding,
    NavigationArrived() => NavigationStatus.arrived,
    NavigationFailed() => NavigationStatus.failed,
  };

  @override
  void start() => cubit.start();

  @override
  void next() => cubit.next();

  @override
  void previous() => cubit.previous();

  @override
  void repeat() => cubit.repeat();

  @override
  void scan() => onScan();

  @override
  bool pickDestination(int number) {
    final current = cubit.state;
    if (current is! NavigationSelecting) return false;
    final index = number - 1;
    if (index < 0 || index >= current.destinations.length) return false;
    cubit.chooseDestination(current.destinations[index]);
    return true;
  }

  @override
  void changeDestination() => cubit.back();

  @override
  void retry() => cubit.retry();

  @override
  void cancel() => cubit.cancel();
}
