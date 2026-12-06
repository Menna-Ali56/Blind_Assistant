import '../../../../core/errors/failures/model_failure.dart';
import '../../../../core/errors/handlers/error_handler.dart';
import '../../../../core/errors/result/result.dart';
import '../../../../core/execution/execution.dart';
import '../../../../core/tasks/task_cancel_token.dart';
import '../../domain/entities/navigation_destination.dart';
import '../../domain/entities/navigation_route_result.dart';
import '../remote/navigation_api.dart';
import '../remote/navigation_constants.dart';

class NavigationCloudProcessor {
  const NavigationCloudProcessor({
    required ExecutionRouter router,
    required NavigationApi api,
    required ErrorHandler errors,
  }) : this._init(router, api, errors);

  const NavigationCloudProcessor._init(this._router, this._api, this._errors);

  final ExecutionRouter _router;
  final NavigationApi _api;
  final ErrorHandler _errors;

  Future<Result<List<NavigationDestination>>> destinations({
    TaskCancelToken? cancel,
  }) => _guardCloud(() => _api.destinations(cancel: cancel));

  Future<Result<NavigationRouteResult>> calculateRoute({
    required String currentQrCode,
    required String destinationId,
    TaskCancelToken? cancel,
  }) => _guardCloud(
    () => _api.calculateRoute(
      currentQrCode: currentQrCode,
      destinationId: destinationId,
      cancel: cancel,
    ),
  );

  Future<Result<T>> _guardCloud<T>(Future<T> Function() action) async {
    final decision = _router.route(ExecutionFeature.route);
    if (decision is Unavailable) return ResultFailure<T>(decision.toFailure());
    if (decision is RunLocal) {
      return ResultFailure<T>(const ModelFailure());
    }
    return _errors.guard(action, context: NavigationConstants.logContext);
  }
}
