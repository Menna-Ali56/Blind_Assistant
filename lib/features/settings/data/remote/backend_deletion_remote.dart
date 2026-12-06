import '../../../../core/auth/token_store.dart';
import '../../../../core/errors/failures/network_failure.dart';
import '../../../../core/errors/handlers/error_handler.dart';
import '../../../../core/errors/result/result.dart';
import '../../../../core/network/connectivity_monitor.dart';
import '../../../../core/tasks/task_id_generator.dart';
import '../../domain/repositories/account_deletion_remote.dart';
import 'deletion_api.dart';
import 'deletion_constants.dart';
import 'deletion_poller.dart';
import 'deletion_store.dart';
import 'deletion_wire.dart';

class BackendDeletionRemote implements AccountDeletionRemote {
  BackendDeletionRemote({
    required DeletionApi api,
    required DeletionStore store,
    required TokenStore tokens,
    required TaskIdGenerator ids,
    required ConnectivityMonitor connectivity,
    ErrorHandler errorHandler = const ErrorHandler(),
    int maxPollAttempts = DeletionConstants.maxPollAttempts,
    Duration pollInterval = DeletionConstants.pollInterval,
    PollDelay? wait,
  }) : this._init(
         api,
         store,
         tokens,
         ids,
         connectivity,
         errorHandler,
         DeletionPoller(
           api: api,
           errors: errorHandler,
           maxAttempts: maxPollAttempts,
           interval: pollInterval,
           wait: wait,
         ),
       );

  BackendDeletionRemote._init(
    this._api,
    this._store,
    this._tokens,
    this._ids,
    this._connectivity,
    this._errors,
    this._poller,
  );

  final DeletionApi _api;
  final DeletionStore _store;
  final TokenStore _tokens;
  final TaskIdGenerator _ids;
  final ConnectivityMonitor _connectivity;
  final ErrorHandler _errors;
  final DeletionPoller _poller;
  PendingDeletion? _active;

  @override
  Future<Result<void>> request() async {
    final current = await _ensurePending();
    if (!_connectivity.isOnline) {
      return const ResultFailure<void>(NetworkFailure());
    }
    return _errors.guard(() async {
      final receipt = await _api.create(current.idempotencyKey);
      final updated = current.withReceipt(
        id: receipt.id,
        newCapability: receipt.capability,
      );
      _active = updated;
      await _store.save(updated);
    }, context: DeletionConstants.logContext);
  }

  Future<Result<DeletionStatusSnapshot>> pollFinalStatus() async {
    final pending = _active ?? await _store.load();
    final id = pending?.requestId;
    final capability = pending?.capability;
    if (id == null || capability == null) {
      return const ResultFailure<DeletionStatusSnapshot>(NetworkFailure());
    }
    final result = await _poller.poll(id: id, capability: capability);
    _active = null;
    await _store.clear();
    await _tokens.clear();
    return result;
  }

  Future<PendingDeletion> _ensurePending() async {
    final existing = _active ?? await _store.load();
    if (existing != null) return existing;
    final created = PendingDeletion(idempotencyKey: _ids.next());
    await _store.save(created);
    return created;
  }
}
