import '../errors/exceptions/contract_exception.dart';
import '../network/api_config.dart';
import '../tasks/task_status.dart';
import '../utils/json_fields.dart';

abstract final class RemoteTaskKeys {
  static const String id = 'id';
  static const String status = 'status';
  static const String result = 'result';
  static const String errorCode = 'errorCode';
}

/// A job that runs on the server, as GET /tasks/{id} describes it
class RemoteTask {
  const RemoteTask({
    required this.id,
    required this.status,
    this.result,
    this.errorCode,
  });

  factory RemoteTask.fromJson(Map<String, dynamic> json) => RemoteTask(
    id: requiredField<String>(json, RemoteTaskKeys.id),
    status: _statusOf(requiredField<String>(json, RemoteTaskKeys.status)),
    result: optionalField<Map<String, dynamic>>(json, RemoteTaskKeys.result),
    errorCode: optionalField<String>(json, RemoteTaskKeys.errorCode),
  );

  /// Reads a whole response body. GET /tasks/{id} wraps the task in
  /// {success, data}, the 202 of POST /ocr/read sends it without the wrapper,
  /// so both shapes are read.
  factory RemoteTask.fromBody(Object? body) {
    final json = asJsonMap(body);
    final data = optionalField<Map<String, dynamic>>(json, ApiKeys.data);
    return RemoteTask.fromJson(data ?? json);
  }

  final String id;
  final TaskStatus status;
  final Map<String, dynamic>? result;
  final String? errorCode;
}

TaskStatus _statusOf(String raw) => switch (raw.toLowerCase()) {
  'pending' || 'queued' || 'accepted' => TaskStatus.pending,
  'processing' || 'running' || 'in_progress' => TaskStatus.processing,
  'completed' || 'succeeded' || 'success' || 'done' => TaskStatus.completed,
  'failed' || 'error' => TaskStatus.failed,
  'cancelled' || 'canceled' => TaskStatus.cancelled,
  _ => throw const ContractException(),
};
