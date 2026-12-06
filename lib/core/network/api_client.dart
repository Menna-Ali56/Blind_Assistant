import 'package:dio/dio.dart';

import '../tasks/task_id_generator.dart';
import 'api_config.dart';
import 'api_error_interceptor.dart';
import 'base_url_interceptor.dart';
import 'request_ids_interceptor.dart';
import 'server_address.dart';

Dio buildApiClient({
  required String baseUrl,
  required TaskIdGenerator ids,
  ServerAddress? serverAddress,
  List<Interceptor> extra = const [],
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      sendTimeout: ApiConfig.sendTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      contentType: Headers.jsonContentType,
    ),
  );
  dio.interceptors.addAll([
    if (serverAddress != null) BaseUrlInterceptor(serverAddress),
    RequestIdsInterceptor(ids),
    ...extra,

    const ApiErrorInterceptor(),
  ]);
  return dio;
}
