import 'dart:async';

import 'package:dio/dio.dart';

import '../constants/app_defaults.dart';
import '../errors/exceptions/timeout_exception.dart';
import '../errors/failures/api_failure.dart';
import '../network/dio_cancel.dart';
import '../tasks/task_cancel_token.dart';
import '../tasks/task_cancelled_exception.dart';
import '../tasks/task_status.dart';
import 'remote_task.dart';
import 'remote_task_api.dart';

/// Asks the server about a task until it ends.
///
/// Returns the finished task. Throws:
/// - TaskCancelledException when the token is cancelled or the server
///   cancelled the task (the server is told to stop in the first case)
/// - ApiFailure when the task failed on the server
/// - AppTimeoutException when it takes longer than [timeout]
class RemoteTaskPoller {
  const RemoteTaskPoller(
    this._api, {
    this.interval = AppDefaults.remoteTaskInterval,
    this.timeout = AppDefaults.remoteTaskTimeout,
  });

  static const String _fallbackErrorCode = 'ERR_INTERNAL_SERVER_ERROR';

  final RemoteTaskApi _api;
  final Duration interval;
  final Duration timeout;

  Future<RemoteTask> waitFor(String id, TaskCancelToken token) async {
    final deadline = DateTime.now().add(timeout);
    final dioToken = dioCancelOf(token);
    while (true) {
      if (token.isCancelled) return _stop(id, const TaskCancelledException());
      final task = await _fetch(id, token, dioToken);
      final outcome = _outcomeOf(task);
      if (outcome != null) return outcome;
      if (DateTime.now().isAfter(deadline)) {
        return _stop(id, const AppTimeoutException());
      }
      await Future.any<void>([
        Future<void>.delayed(interval),
        token.whenCancelled,
      ]);
    }
  }

  Future<RemoteTask> _fetch(
    String id,
    TaskCancelToken token,
    CancelToken dioToken,
  ) async {
    try {
      return await _api.get(id, cancelToken: dioToken);
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) {
        return _stop(id, const TaskCancelledException());
      }
      rethrow;
    }
  }

  RemoteTask? _outcomeOf(RemoteTask task) => switch (task.status) {
    TaskStatus.completed => task,
    TaskStatus.cancelled => throw const TaskCancelledException(),
    TaskStatus.failed => throw ApiFailure.fromCode(
      task.errorCode ?? _fallbackErrorCode,
    ),
    TaskStatus.pending || TaskStatus.processing => null,
  };

  /// Tells the server to stop, then ends with [error]. A failed cancel call
  /// must not hide the real reason, so its error is dropped.
  Future<Never> _stop(String id, Object error) async {
    try {
      await _api.cancel(id);
    } catch (_) {
      // the server finishes or drops the task on its own
    }
    throw error;
  }
}
