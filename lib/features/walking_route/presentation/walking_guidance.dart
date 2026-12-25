part of 'walking_route_cubit.dart';

/// The part that runs while the user walks
mixin WalkingGuidance on BaseCubit<WalkingRouteState> {
  WalkPositions get _positions;
  WalkingRouteVoice get _voice;
  Stream<bool> get _online;

  WalkGuide? _guide;
  StreamSubscription<bool>? _network;

  void follow(WalkRoute route, {bool isSaved = false}) {
    _stopGuide();
    final guide = _guide = WalkGuide(_positions, route, onCue: _onCue);
    _show(guide.tracker);
    _voice.start(route, isSaved: isSaved);
    _voice.step(guide.tracker);
    _network = _online.where((online) => !online).listen((_) {
      _voice.savedAge(route);
    });
    guide.start();
  }

  void repeatStep() {
    final tracker = _guide?.tracker;
    if (tracker == null) return;
    tracker.trouble == WalkTrouble.none
        ? _voice.step(tracker)
        : _voice.trouble(tracker.trouble);
  }

  /// Tells what comes after this step and moves nothing
  void tellNext() {
    final tracker = _guide?.tracker;
    if (tracker == null) return;
    tracker.trouble == WalkTrouble.none
        ? _voice.soon(tracker)
        : _voice.trouble(tracker.trouble);
  }

  void _onCue(WalkCue cue) {
    final tracker = _guide?.tracker;
    if (tracker == null || isClosed) return;
    if (cue == WalkCue.arrived) {
      _stopGuide();
      safeEmit(
        WalkingRouteState(stage: WalkStage.arrived, route: tracker.route),
      );
      return _voice.arrived(tracker.route);
    }
    _show(tracker);
    switch (cue) {
      case WalkCue.step:
        _voice.step(tracker);
      case WalkCue.soon:
        _voice.soon(tracker);
      case WalkCue.signalBack:
        _voice.signalBack();
        _voice.step(tracker);
      case WalkCue.weakSignal || WalkCue.offRoute:
        _voice.trouble(tracker.trouble);
      case WalkCue.none || WalkCue.arrived:
        break;
    }
  }

  void _show(WalkTracker tracker) => safeEmit(
    WalkingRouteState(
      stage: WalkStage.guiding,
      route: tracker.route,
      stepIndex: tracker.stepIndex,
      metersLeft: tracker.metersLeft,
      trouble: tracker.trouble,
    ),
  );

  void _stopGuide() {
    _guide?.stop();
    _guide = null;
    unawaited(_network?.cancel());
    _network = null;
  }
}
