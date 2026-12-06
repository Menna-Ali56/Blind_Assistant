import 'package:dio/dio.dart';

import '../network/api_config.dart';
import 'session_provider.dart';

typedef RequestRetry = Future<Response<dynamic>> Function(RequestOptions);

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._session, this._retry);

  static const String retriedExtra = 'authRetried';
  static const int unauthorized = 401;

  final SessionProvider _session;
  final RequestRetry _retry;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _session.accessToken();
    if (token != null) {
      options.headers[ApiHeaders.authorization] = '${ApiHeaders.bearer} $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    if (!_canRetry(err) || !await _session.renew()) {
      handler.next(err);
      return;
    }
    options.extra[retriedExtra] = true;
    final body = options.data;
    if (body is FormData) options.data = body.clone();
    try {
      handler.resolve(await _retry(options));
    } on DioException catch (error) {
      handler.next(error);
    }
  }

  bool _canRetry(DioException err) =>
      err.response?.statusCode == unauthorized &&
      err.requestOptions.extra[retriedExtra] != true &&
      err.requestOptions.extra[ApiHeaders.skipRefreshExtra] != true;
}
