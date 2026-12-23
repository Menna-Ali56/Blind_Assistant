import 'package:flutter/foundation.dart';

abstract final class ServerAddressConstants {
  static const String storageKey = 'network.server_address.v1';
  static const String logContext = 'server_address';
  static const String failureCode = 'INVALID_SERVER_ADDRESS';
  static const String failureMessageKey = 'invalid_server_address';
  static const String insecureCode = 'INSECURE_SERVER_ADDRESS';
  static const String insecureMessageKey = 'insecure_server_address';

  /// A release build talks to https only, a local test server needs http
  static const bool allowHttp = !kReleaseMode;
  static const String httpScheme = 'http';
  static const String httpsScheme = 'https';
  static const String empty = '';
  static const String exampleUrl = allowHttp
      ? 'http://192.168.1.20:3000'
      : 'https://server.example.com';
  static const String setupSpeechKey = 'server_address_setup';
  static const String feedbackSpeechKey = 'server_address_feedback';
  static const String speechOwner = 'settings_server_address';
  static const Duration healthTimeout = Duration(seconds: 5);
}
