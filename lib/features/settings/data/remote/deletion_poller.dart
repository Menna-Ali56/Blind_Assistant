import '../../../../core/errors/handlers/error_handler.dart';
import '../../../../core/errors/result/result.dart';
import 'deletion_api.dart';
import 'deletion_constants.dart';
import 'deletion_wire.dart';

typedef PollDelay = Future<void> Function(Duration delay);

class DeletionPoller {
  const DeletionPoller({
    required DeletionApi api,
    ErrorHandler errors = const ErrorHandler(),
    int maxAttempts = DeletionConstants.maxPollAttempts,
    Duration interval = DeletionConstants.pollInterval,
    PollDelay? wait,
  }) : this._init(api, errors, maxAttempts, interval, wait);

  const DeletionPoller._init(
    this._api,
    this._errors,
    this._maxAttempts,
    this._interval,
    PollDelay? wait,
  ) : _wait = wait ?? Future<void>.delayed;

  final DeletionApi _api;
  final ErrorHandler _errors;
  final int _maxAttempts;
  final Duration _interval;
  final PollDelay _wait;

  Future<Result<DeletionStatusSnapshot>> poll({
    required String id,
    required String capability,
  }) async {
    late Result<DeletionStatusSnapshot> last;
    for (var i = 0; i < _maxAttempts; i++) {
      last = await _errors.guard(
        () => _api.getStatus(requestId: id, capability: capability),
        context: DeletionConstants.logContext,
      );
      final terminal = last.fold(
        onSuccess: (s) => s.isTerminal,
        onFailure: (_) => false,
      );
      if (terminal) return last;
      if (i + 1 < _maxAttempts) await _wait(_interval);
    }
    return last;
  }
}
