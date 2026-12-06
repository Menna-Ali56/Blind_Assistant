import 'package:dio/dio.dart';

import '../network/api_config.dart';
import '../network/api_paths.dart';

class LogoutApi {
  const LogoutApi(this._dio);

  /// Must be the app Dio, the one that adds the bearer token
  final Dio _dio;

  Future<void> logout() async {
    await _dio.post<dynamic>(
      ApiPaths.authLogout,
      options: Options(extra: {ApiHeaders.skipRefreshExtra: true}),
    );
  }
}
