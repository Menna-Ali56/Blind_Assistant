import '../../navigation/contracts/navigation_controller.dart';
import 'walking_route_cubit.dart';
import 'walking_route_state.dart';

/// Lets the same voice commands steer a walk outside and an indoor one
class WalkingRouteController implements NavigationController {
  const WalkingRouteController(this._cubit);

  final WalkingRouteCubit _cubit;

  @override
  NavigationStatus get status => switch (_cubit.state.stage) {
    WalkStage.notReady || WalkStage.asking => NavigationStatus.idle,
    WalkStage.searching || WalkStage.planning => NavigationStatus.loading,
    WalkStage.choosing => NavigationStatus.selecting,
    WalkStage.guiding => NavigationStatus.guiding,
    WalkStage.arrived => NavigationStatus.arrived,
    WalkStage.failed => NavigationStatus.failed,
  };

  @override
  void start() => _cubit.open();

  @override
  void next() => _cubit.tellNext();

  @override
  void previous() => _cubit.repeatStep();

  @override
  void repeat() => _cubit.repeatStep();

  /// A walk outside has no code to scan
  @override
  void scan() {}

  @override
  bool pickDestination(int number) {
    final places = _cubit.state.places;
    if (number < 1 || number > places.length) return false;
    _cubit.choose(places[number - 1]);
    return true;
  }

  @override
  void changeDestination() => _cubit.cancel();

  @override
  void retry() => _cubit.retry();

  @override
  void cancel() => _cubit.cancel();
}
