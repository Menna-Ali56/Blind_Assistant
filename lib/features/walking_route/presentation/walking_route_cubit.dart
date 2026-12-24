import 'dart:async';

import '../../../core/cubit/base_cubit.dart';
import '../../../core/errors/failures/connection_failure.dart';
import '../../../core/errors/failures/failure.dart';
import '../../../core/errors/failures/location_failure.dart';
import '../../../core/errors/failures/not_ready_failure.dart';
import '../../../core/errors/supervisors/error_supervisor.dart';
import '../../../core/tasks/task_cancel_token.dart';
import '../contracts/saved_walk.dart';
import '../contracts/walk_positions.dart';
import '../contracts/walking_route_service.dart';
import '../domain/walk_place.dart';
import '../domain/walk_route.dart';
import '../flow/first_position.dart';
import '../flow/walk_guide.dart';
import '../flow/walk_limits.dart';
import '../flow/walk_tracker.dart';
import 'walking_route_state.dart';
import 'walking_route_voice.dart';

part 'walking_guidance.dart';

/// Find a place, plan the walk, then follow it step by step
class WalkingRouteCubit extends BaseCubit<WalkingRouteState>
    with WalkingGuidance {
  WalkingRouteCubit({
    required this._service,
    required this._positions,
    required this._store,
    required this._voice,
    required this._supervisor,
    required this._askLocation,
    this._online = const Stream<bool>.empty(),
    this._firstPosition = WalkLimits.firstPosition,
  }) : super(const WalkingRouteState());

  static const String _reportSource = 'walking_route';

  final WalkingRouteService _service;
  @override
  final WalkPositions _positions;
  final SavedWalk _store;
  @override
  final WalkingRouteVoice _voice;
  final ErrorSupervisor _supervisor;

  /// Shows the system question for the position
  final Future<void> Function() _askLocation;
  @override
  final Stream<bool> _online;
  final Duration _firstPosition;
  TaskCancelToken? _token;
  void Function()? _again;

  void open() {
    if (_service.isReady) return _voice.askPlace();
    const failure = NotReadyFailure();
    safeEmit(
      const WalkingRouteState(stage: WalkStage.notReady, failure: failure),
    );
    _voice.failure(failure);
  }

  Future<void> search(String text) async {
    final query = text.trim();
    if (query.isEmpty) return _voice.askPlace();
    final token = _begin(() => search(query), WalkStage.searching);
    await _askLocation();
    if (_isOld(token)) return;
    final result = await _service.search(query, cancel: token);
    if (_isOld(token)) return;
    await result.fold<Future<void>>(
      onSuccess: (places) async {
        safeEmit(WalkingRouteState(stage: WalkStage.choosing, places: places));
        _voice.places(places);
      },
      onFailure: _failWithSaved,
    );
  }

  Future<void> choose(WalkPlace place) async {
    final token = _begin(() => choose(place), WalkStage.planning);
    final from = await firstGoodPosition(_positions, _firstPosition);
    if (_isOld(token)) return;
    if (from == null) return _fail(const LocationFailure());
    final result = await _service.plan(from, place, cancel: token);
    if (_isOld(token)) return;
    await result.fold<Future<void>>(
      onSuccess: (route) async {
        follow(route);
        await _store.write(route).onError((_, _) {});
      },
      onFailure: _failWithSaved,
    );
  }

  void useSaved() {
    final saved = state.saved;
    if (saved != null) follow(saved, isSaved: true);
  }

  void retry() => _again?.call();

  void replan() {
    final route = state.route;
    if (route != null) unawaited(choose(route.place));
  }

  void cancel() {
    _drop();
    safeEmit(const WalkingRouteState());
    _voice.stopped();
  }

  TaskCancelToken _begin(void Function() again, WalkStage stage) {
    _drop();
    _again = again;
    safeEmit(WalkingRouteState(stage: stage, route: state.route));
    _voice.working();
    return _token = TaskCancelToken();
  }

  bool _isOld(TaskCancelToken token) => isClosed || !identical(token, _token);

  Future<void> _failWithSaved(Failure failure) async {
    final token = _token;
    final saved = isConnectionFailure(failure) ? await _store.read() : null;
    if (isClosed || !identical(token, _token)) return;
    _fail(failure, saved: saved);
  }

  void _fail(Failure failure, {WalkRoute? saved}) {
    safeEmit(
      WalkingRouteState(
        stage: WalkStage.failed,
        failure: failure,
        saved: saved,
      ),
    );
    _supervisor.reportFailure(failure, source: _reportSource);
  }

  void _drop() {
    _token?.cancel();
    _token = null;
    _stopGuide();
    _voice.stop();
  }

  @override
  Future<void> close() {
    _drop();
    return super.close();
  }
}
