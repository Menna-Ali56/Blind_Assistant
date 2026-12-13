abstract final class DisclaimerSettings {
  /// Raise this when the disclaimer text changes so users accept it again
  static const int version = 1;

  static const String storageKey = 'cane_disclaimer.v1';
  static const String versionField = 'version';
  static const String acceptedAtField = 'acceptedAt';

  static const String path = '/cane-disclaimer';
  static const String fromParam = 'from';

  static const String ownerId = 'cane_disclaimer';
  static const String logContext = 'cane_disclaimer';
}
