abstract final class ServerAddressConstants {
  static const String storageKey = 'network.server_address.v1';
  static const String logContext = 'server_address';
  static const String failureCode = 'INVALID_SERVER_ADDRESS';
  static const String failureMessageKey = 'invalid_server_address';
  static const String httpScheme = 'http';
  static const String httpsScheme = 'https';
  static const String empty = '';
  static const String exampleUrl = 'http://192.168.1.20:3000';
  static const String setupSpeechKey = 'server_address_setup';
  static const String feedbackSpeechKey = 'server_address_feedback';
  static const String speechOwner = 'settings_server_address';
  static const Duration healthTimeout = Duration(seconds: 5);
}
