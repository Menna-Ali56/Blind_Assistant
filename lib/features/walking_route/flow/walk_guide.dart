import 'dart:async';

import '../contracts/walk_positions.dart';
import '../domain/walk_position.dart';
import '../domain/walk_route.dart';
import 'walk_limits.dart';
import 'walk_tracker.dart';

/// Listens to the phone position while a route is followed
class WalkGuide {
  WalkGuide(
    this._positions,
    WalkRoute route, {
    required this._onCue,
    this._silence = WalkLimits.silence,
  }) : tracker = WalkTracker(route);

  final WalkPositions _positions;
  final void Function(WalkCue cue) _onCue;
  final Duration _silence;
  final WalkTracker tracker;
  StreamSubscription<WalkPosition>? _subscription;
  Timer? _quiet;

  void start() {
    _subscription = _positions.watch().listen(
      _onPosition,
      onError: (Object _) => _onCue(tracker.onSilence()),
    );
    _waitForNext();
  }

  void stop() {
    _quiet?.cancel();
    unawaited(_subscription?.cancel());
    _subscription = null;
  }

  void _onPosition(WalkPosition position) {
    _waitForNext();
    _onCue(tracker.onPosition(position));
  }

  void _waitForNext() {
    _quiet?.cancel();
    _quiet = Timer(_silence, () => _onCue(tracker.onSilence()));
  }
}
