import '../../../core/errors/result/result.dart';
import '../../../core/tasks/task_cancel_token.dart';
import '../domain/walk_place.dart';
import '../domain/walk_point.dart';
import '../domain/walk_route.dart';

/// Finds places and plans a walk to one of them
abstract interface class WalkingRouteService {
  /// False while no service can answer
  bool get isReady;

  Future<Result<List<WalkPlace>>> search(
    String text, {
    TaskCancelToken? cancel,
  });

  Future<Result<WalkRoute>> plan(
    WalkPoint from,
    WalkPlace to, {
    TaskCancelToken? cancel,
  });
}
