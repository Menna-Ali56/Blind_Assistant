import '../../../../core/errors/failures/failure.dart';
import '../../../../core/errors/handlers/error_logger.dart';
import '../../../../core/errors/result/result.dart';
import '../../contracts/destinations_outcome.dart';
import '../../contracts/navigation_cache.dart';
import '../../contracts/navigation_source.dart';
import '../../contracts/route_outcome.dart';
import '../cache/cache_settings.dart';
import '../../../../core/errors/failures/connection_failure.dart';

/// Reads cached destinations and routes only on connection failures
class CacheFallbackReader {
  CacheFallbackReader({
    required this.cache,
    this.logger = const ErrorLogger(),
    this.maxAge = CacheSettings.routeMaxAge,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final NavigationCache cache;
  final ErrorLogger logger;
  final Duration maxAge;
  final DateTime Function() _now;

  Future<Result<DestinationsOutcome>> destinations(Failure failure) async {
    if (!isConnectionFailure(failure)) return ResultFailure(failure);
    try {
      final cached = await cache.readDestinations();
      if (cached == null) return ResultFailure(failure);
      return ResultSuccess(
        DestinationsOutcome(
          destinations: cached.destinations,
          source: NavigationSource.cache,
        ),
      );
    } catch (error, stackTrace) {
      logger.log(error, stackTrace, context: CacheSettings.logContext);
      return ResultFailure(failure);
    }
  }

  Future<Result<RouteOutcome>> route({
    required Failure failure,
    required String qrCode,
    required String destinationId,
  }) async {
    if (!isConnectionFailure(failure)) return ResultFailure(failure);
    try {
      final cached = await cache.readRoute(
        qrCode: qrCode,
        destinationId: destinationId,
      );
      if (cached == null) return ResultFailure(failure);
      final isStale = _now().toUtc().difference(cached.savedAt) > maxAge;
      return ResultSuccess(
        RouteOutcome(
          route: cached.route,
          source: NavigationSource.cache,
          savedAt: cached.savedAt,
          isStale: isStale,
        ),
      );
    } catch (error, stackTrace) {
      logger.log(error, stackTrace, context: CacheSettings.logContext);
      return ResultFailure(failure);
    }
  }
}
