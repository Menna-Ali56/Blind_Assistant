import 'package:dio/dio.dart';

import '../tasks/task_id_generator.dart';
import 'api_config.dart';

class RequestIdsInterceptor extends Interceptor {
  RequestIdsInterceptor(this._ids);

  final TaskIdGenerator _ids;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final given = options.extra[ApiHeaders.clientTaskIdExtra];
    final id = given is String ? given : _ids.next();
    options.headers[ApiHeaders.clientTaskId] = id;
    options.headers[ApiHeaders.correlationId] = id;
    handler.next(options);
  }
}
