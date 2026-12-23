abstract final class ApiPaths {
  static const String health = '/health';
  static const String guestAuth = '/auth/guest';
  static const String refreshAuth = '/auth/refresh';
  static const String consents = '/users/me/consents';
  static const String preferences = '/users/me/preferences';
  static const String transcribe = '/voice/transcribe';
  static const String voiceCommand = '/voice/command';
  static const String deletionRequests = '/deletion/requests';
  static const String ocrRead = '/ocr/read';
  static const String authLogout = '/auth/logout';
  static const String visionDescribe = '/vision/describe';
  static const String visionAsk = '/vision/ask';
  static const String visionCurrency = '/vision/currency';
  static const String visionColor = '/vision/color';
  static const String visionTrafficSigns = '/vision/traffic-signs';
  static const String visionFaceExpression = '/vision/face-expression';
  static const String navigationDestinations = '/navigation/destinations';
  static const String navigationRoute = '/navigation/route';
  static const String walkPlaces = '/navigation/walk/places';
  static const String walkRoute = '/navigation/walk/route';

  static String deletionStatus(String id) => '$deletionRequests/$id';

  static String task(String id) => '/tasks/$id';
  static String taskCancel(String id) => '/tasks/$id/cancel';
}

abstract final class ApiQuery {
  static const String asyncKey = 'async';
}
