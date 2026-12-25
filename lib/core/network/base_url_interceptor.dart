import 'package:dio/dio.dart';

import '../errors/failures/network_failure.dart';
import 'server_address.dart';
import 'server_address_constants.dart';

/// Updates each request base URL from current server address
class BaseUrlInterceptor extends Interceptor {
  const BaseUrlInterceptor(this._address);

  final ServerAddress _address;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!_address.hasAddress) {
      handler.reject(
        DioException.connectionError(
          requestOptions: options,
          reason: ServerAddressConstants.logContext,
          error: const ServerAddressMissingFailure(),
        ),
      );
      return;
    }
    options.baseUrl = _address.apiBaseUrl;
    handler.next(options);
  }
}
