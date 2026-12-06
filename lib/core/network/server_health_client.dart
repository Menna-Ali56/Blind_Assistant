import 'package:dio/dio.dart';

import '../errors/handlers/error_handler.dart';
import '../errors/result/result.dart';
import 'api_config.dart';
import 'api_paths.dart';
import 'server_address.dart';
import 'server_address_constants.dart';

class ServerHealthClient {
  const ServerHealthClient(
    this._dio, {
    ErrorHandler errorHandler = const ErrorHandler(),
  }) : _errors = errorHandler;

  final Dio _dio;
  final ErrorHandler _errors;

  Future<Result<void>> check(String rawAddress) {
    final normalized = ServerAddress.normalize(rawAddress);
    if (normalized == null) {
      return Future<Result<void>>.value(
        const ResultFailure<void>(ServerAddressFailure()),
      );
    }
    final target = Uri.parse(
      '$normalized${ApiConfig.apiPrefix}${ApiPaths.health}',
    );
    return _errors.guard(() async {
      await _dio.getUri<dynamic>(
        target,
        options: Options(
          sendTimeout: ServerAddressConstants.healthTimeout,
          receiveTimeout: ServerAddressConstants.healthTimeout,
        ),
      );
    }, context: ServerAddressConstants.logContext);
  }
}
