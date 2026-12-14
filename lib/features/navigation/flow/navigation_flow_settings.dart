/// Settings and constants for turn by turn navigation flow
abstract final class NavigationFlowSettings {
  static const Duration reminderInterval = Duration(seconds: 25);
  static const int maxReminders = 2;
  static const Duration stepExpiry = Duration(seconds: 12);

  static const String ownerId = 'navigation';
  static const String stepKey = 'navigation_step';
  static const String statusKey = 'navigation_status';
  static const String logContext = 'navigation_flow';

  static const String routeFailedCode = 'ERR_ROUTE_CALCULATION_FAILED';
  static const String notFoundCode = 'ERR_NOT_FOUND';
  static const String qrInvalidKey = 'qr_invalid';
  static const String qrNotFoundKey = 'qr_not_found';
  static const String destinationNotFoundKey = 'destination_not_found';

  static const String destinationParam = 'destination';
  static const String startParam = 'start';
  static const String metersParam = 'meters';
  static const String stepsParam = 'steps';
  static const String indexParam = 'index';
  static const String totalParam = 'total';
  static const String instructionParam = 'instruction';
}
