/// Settings and JSON keys for offline navigation file cache
abstract final class CacheSettings {
  static const String fileName = 'navigation_cache.json';
  static const String tempSuffix = '.tmp';
  static const String logContext = 'navigation_cache';
  static const String keySeparator = '::';

  static const int schemaVersion = 1;
  static const int maxSavedRoutes = 20;
  static const Duration routeMaxAge = Duration(days: 7);
  static const int serverErrorMinStatus = 500;

  static const String versionKey = 'version';
  static const String destinationsKey = 'destinations';
  static const String destinationsSavedAtKey = 'destinationsSavedAt';
  static const String routesKey = 'routes';
  static const String savedAtKey = 'savedAt';
  static const String routeKey = 'route';
}
