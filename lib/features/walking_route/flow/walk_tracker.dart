import 'dart:math';

import '../domain/walk_position.dart';
import '../domain/walk_route.dart';
import 'walk_limits.dart';

/// What the user must hear after a new position
enum WalkCue { none, step, soon, arrived, weakSignal, signalBack, offRoute }

enum WalkTrouble { none, weakSignal, offRoute }

/// Follows one route, it holds no timers and speaks nothing itself
///
/// While there is trouble no turn is told, because a turn at the wrong place
/// is worse than silence
class WalkTracker {
  WalkTracker(this.route) : _closest = route.steps.first.meters;

  final WalkRoute route;
  int stepIndex = 0;
  int? metersLeft;
  WalkTrouble trouble = WalkTrouble.none;

  /// The straight way to the end is never longer than the step itself
  double _closest;
  bool _soonTold = false;

  WalkStep get step => route.steps[stepIndex];
  bool get isLastStep => stepIndex == route.steps.length - 1;
  WalkStep? get nextStep => isLastStep ? null : route.steps[stepIndex + 1];

  WalkCue onPosition(WalkPosition position) {
    if (trouble == WalkTrouble.offRoute) return WalkCue.none;
    final limit = trouble == WalkTrouble.weakSignal
        ? WalkLimits.clearAccuracyMeters
        : WalkLimits.maxAccuracyMeters;
    if (position.accuracyMeters > limit) {
      return onSilence();
    }
    final left = position.point.metersTo(step.end);
    metersLeft = left.round();
    if (trouble == WalkTrouble.weakSignal) {
      trouble = WalkTrouble.none;
      return WalkCue.signalBack;
    }
    if (left <= WalkLimits.arriveMeters) {
      return isLastStep ? WalkCue.arrived : _goTo(stepIndex + 1);
    }
    _closest = min(_closest, left);
    if (left > _closest + WalkLimits.offRouteMeters) {
      trouble = WalkTrouble.offRoute;
      metersLeft = null;
      return WalkCue.offRoute;
    }
    if (_soonTold || left > WalkLimits.soonMeters) return WalkCue.none;
    _soonTold = true;
    return WalkCue.soon;
  }

  /// No position came for a while, or none that is good enough
  WalkCue onSilence() {
    if (trouble != WalkTrouble.none) return WalkCue.none;
    trouble = WalkTrouble.weakSignal;
    metersLeft = null;
    return WalkCue.weakSignal;
  }

  WalkCue _goTo(int index) {
    stepIndex = index;
    metersLeft = null;
    _closest = step.meters;
    _soonTold = false;
    return WalkCue.step;
  }
}
