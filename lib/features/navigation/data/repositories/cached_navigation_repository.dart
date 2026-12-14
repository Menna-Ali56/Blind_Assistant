import '../../../../core/errors/handlers/error_logger.dart';
import '../../../../core/errors/result/result.dart';
import '../../../../core/tasks/task_cancel_token.dart';
import '../../contracts/destinations_outcome.dart';
import '../../contracts/navigation_cache.dart';
import '../../contracts/navigation_repository.dart';
import '../../contracts/navigation_source.dart';
import '../../contracts/route_outcome.dart';
import '../cache/cache_settings.dart';
import '../processors/navigation_cloud_processor.dart';
import 'cache_fallback_reader.dart';

/// Composes cloud navigation with offline file cache fallback
class CachedNavigationRepository implements NavigationRepository {
  CachedNavigationRepository({
    required this.processor,
    required this.cache,
    this.logger = const ErrorLogger(),
    Duration maxAge = CacheSettings.routeMaxAge,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       _fallback = CacheFallbackReader(
         cache: cache,
         logger: logger,
         maxAge: maxAge,
         now: now,
       );

  final NavigationCloudProcessor processor;
  final NavigationCache cache;
  final ErrorLogger logger;
  final DateTime Function() _now;
  final CacheFallbackReader _fallback;

  @override
  Future<Result<DestinationsOutcome>> destinations({
    TaskCancelToken? cancel,
  }) async {
    final result = await processor.destinations(cancel: cancel);
    return result.fold(
      onSuccess: (items) async {
        await _safeWrite(() => cache.writeDestinations(items));
        return ResultSuccess(
          DestinationsOutcome(
            destinations: items,
            source: NavigationSource.cloud,
          ),
        );
      },
      onFailure: _fallback.destinations,
    );
  }

  @override
  Future<Result<RouteOutcome>> route({
    required String qrCode,
    required String destinationId,
    TaskCancelToken? cancel,
  }) async {
    final result = await processor.calculateRoute(
      currentQrCode: qrCode,
      destinationId: destinationId,
      cancel: cancel,
    );
    return result.fold(
      onSuccess: (routeResult) async {
        await _safeWrite(
          () => cache.writeRoute(
            qrCode: qrCode,
            destinationId: destinationId,
            route: routeResult,
          ),
        );
        return ResultSuccess(
          RouteOutcome(
            route: routeResult,
            source: NavigationSource.cloud,
            savedAt: _now().toUtc(),
            isStale: false,
          ),
        );
      },
      onFailure: (failure) => _fallback.route(
        failure: failure,
        qrCode: qrCode,
        destinationId: destinationId,
      ),
    );
  }

  Future<void> _safeWrite(Future<void> Function() action) async {
    try {
      await action();
    } catch (error, stackTrace) {
      logger.log(error, stackTrace, context: CacheSettings.logContext);
    }
  }
}
