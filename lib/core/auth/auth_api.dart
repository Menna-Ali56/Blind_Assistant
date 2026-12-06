import 'package:dio/dio.dart';

import '../network/api_config.dart';
import '../network/api_envelope.dart';
import '../network/api_paths.dart';
import '../utils/json_fields.dart';
import 'token_pair.dart';

abstract final class AuthKeys {
  static const String language = 'preferredLanguage';
  static const String platform = 'devicePlatform';
}

class AuthApi {
  const AuthApi(this._dio);

  final Dio _dio;

  Future<TokenPair> guest({required String locale}) async {
    final response = await _dio.post<dynamic>(
      ApiPaths.guestAuth,
      data: {
        AuthKeys.language: locale,
        AuthKeys.platform: ApiConfig.devicePlatform,
      },
    );
    return parseSuccess(
      response.data,
      (data) => TokenPair.fromJson(
        requiredField<Map<String, dynamic>>(data, TokenKeys.tokens),
      ),
    ).data;
  }

  Future<TokenPair> refresh(String refreshToken) async {
    final response = await _dio.post<dynamic>(
      ApiPaths.refreshAuth,
      data: {
        TokenKeys.refresh: refreshToken,
        AuthKeys.platform: ApiConfig.devicePlatform,
      },
    );
    return parseSuccess(response.data, TokenPair.fromJson).data;
  }
}
