import '../../../core/errors/failures/not_ready_failure.dart';
import '../../../core/errors/result/result.dart';
import '../../../core/tasks/task_cancel_token.dart';
import '../contracts/walking_route_service.dart';
import '../domain/walk_place.dart';
import '../domain/walk_point.dart';
import '../domain/walk_route.dart';

/// Used until the server can plan a walk, it never makes up a way
class WaitingWalkingRouteService implements WalkingRouteService {
  const WaitingWalkingRouteService();

  @override
  bool get isReady => false;

  @override
  Future<Result<List<WalkPlace>>> search(
    String text, {
    TaskCancelToken? cancel,
  }) async => const ResultFailure<List<WalkPlace>>(NotReadyFailure());

  @override
  Future<Result<WalkRoute>> plan(
    WalkPoint from,
    WalkPlace to, {
    TaskCancelToken? cancel,
  }) async => const ResultFailure<WalkRoute>(NotReadyFailure());
}
