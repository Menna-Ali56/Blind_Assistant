import 'package:dio/dio.dart';

import '../network/api_config.dart';
import '../network/api_paths.dart';
import 'remote_task.dart';

class RemoteTaskApi {
  const RemoteTaskApi(this._dio);

  final Dio _dio;

  /// GET /api/v1/tasks/{id}
  Future<RemoteTask> get(String id, {CancelToken? cancelToken}) async {
    final response = await _dio.get<dynamic>(
      ApiPaths.task(id),
      cancelToken: cancelToken,
    );
    return RemoteTask.fromBody(response.data);
  }

  /// POST /api/v1/tasks/{id}/cancel
  /// Best effort: a 401 or 404 here (expired token, task already gone) must
  /// not renew the session, or a cancel sent during logout would bring a
  /// new guest session back.
  Future<void> cancel(String id) async {
    await _dio.post<dynamic>(
      ApiPaths.taskCancel(id),
      options: Options(extra: {ApiHeaders.skipRefreshExtra: true}),
    );
  }
}
