import 'dart:io';

abstract final class ApiConfig {
  static const String baseUrl = String.fromEnvironment('API_BASE_URL');
  static const String apiPrefix = '/api/v1';
  static const Duration connectTimeout = Duration(seconds: 5);
  static const Duration sendTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 15);

  static String get apiBaseUrl => baseUrl.isEmpty ? '' : '$baseUrl$apiPrefix';
  static String get devicePlatform => Platform.operatingSystem;
}

abstract final class ApiHeaders {
  static const String clientTaskId = 'X-Client-Task-Id';
  static const String clientTaskIdExtra = 'clientTaskId';
  static const String correlationId = 'X-Correlation-ID';
  static const String authorization = 'Authorization';
  static const String bearer = 'Bearer';
  static const String idempotencyKey = 'Idempotency-Key';
  static const String deletionCapability = 'X-Deletion-Capability';

  /// Keep the token but never renew the session on a 401. For calls that
  /// must not start a new guest session (logout, best effort cancel).
  static const String skipRefreshExtra = 'skipRefresh';
}

abstract final class ApiKeys {
  static const String success = 'success';
  static const String errorCode = 'errorCode';
  static const String requestId = 'requestId';
  static const String data = 'data';
  static const String meta = 'meta';
  static const String modelName = 'modelName';
  static const String modelVersion = 'modelVersion';
  static const String processingTimeMs = 'processingTimeMs';
  static const String imageBase64 = 'imageBase64';
}
