/// The numbers that decide when a step is told and when guidance stops
///
/// They are first values and were never measured on a real street
abstract final class WalkLimits {
  /// A position less sure than this cannot tell one street from the next
  static const double maxAccuracyMeters = 25;

  /// Better than the limit above so guidance does not stop and start again
  static const double clearAccuracyMeters = 18;

  /// Closer than this to the end of a step the next one is told
  static const double arriveMeters = 12;

  /// The next step is announced once from this far
  static const double soonMeters = 30;

  /// This much farther away than the closest point means a wrong way
  static const double offRouteMeters = 40;

  static const Duration silence = Duration(seconds: 10);

  static const Duration firstPosition = Duration(seconds: 30);
}
