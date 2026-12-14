import '../../../core/errors/result/result.dart';
import '../../../core/tasks/task_cancel_token.dart';
import 'destinations_outcome.dart';
import 'route_outcome.dart';

abstract interface class NavigationRepository {
  Future<Result<DestinationsOutcome>> destinations({TaskCancelToken? cancel});

  Future<Result<RouteOutcome>> route({
    required String qrCode,
    required String destinationId,
    TaskCancelToken? cancel,
  });
}
