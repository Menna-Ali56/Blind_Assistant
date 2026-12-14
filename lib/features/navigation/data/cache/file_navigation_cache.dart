import 'package:path_provider/path_provider.dart';

import '../../../../core/errors/handlers/error_logger.dart';
import '../../contracts/cached_destinations.dart';
import '../../contracts/cached_route.dart';
import '../../contracts/navigation_cache.dart';
import '../../domain/entities/navigation_destination.dart';
import '../../domain/entities/navigation_route_result.dart';
import 'cache_codec.dart';
import 'cache_file_store.dart';
import 'cache_settings.dart';
import 'cache_snapshot.dart';

/// Stores cached navigation destinations and routes with oldest eviction
class FileNavigationCache implements NavigationCache {
  FileNavigationCache({
    CacheDirectoryLookup directory = getApplicationSupportDirectory,
    CacheCodec codec = const CacheCodec(),
    this.maxRoutes = CacheSettings.maxSavedRoutes,
    ErrorLogger logger = const ErrorLogger(),
    DateTime Function()? now,
  }) : _store = CacheFileStore(
         directory: directory,
         codec: codec,
         logger: logger,
       ),
       _now = now ?? DateTime.now;

  final CacheFileStore _store;
  final int maxRoutes;
  final DateTime Function() _now;

  @override
  Future<CachedDestinations?> readDestinations() =>
      _readSafely(() async => (await _store.read()).destinations);

  @override
  Future<void> writeDestinations(
    List<NavigationDestination> destinations,
  ) async {
    final current = await _store.read();
    final entry = CachedDestinations(
      destinations: List.unmodifiable(destinations),
      savedAt: _now().toUtc(),
    );
    await _store.write(
      CacheSnapshot(destinations: entry, routes: current.routes),
    );
  }

  @override
  Future<CachedRoute?> readRoute({
    required String qrCode,
    required String destinationId,
  }) => _readSafely(
    () async => (await _store.read()).routes[_key(qrCode, destinationId)],
  );

  @override
  Future<void> writeRoute({
    required String qrCode,
    required String destinationId,
    required NavigationRouteResult route,
  }) async {
    final current = await _store.read();
    final routes = Map<String, CachedRoute>.of(current.routes);
    routes[_key(qrCode, destinationId)] = CachedRoute(
      route: route,
      savedAt: _now().toUtc(),
    );
    while (routes.length > maxRoutes) {
      final oldest = routes.entries.reduce(
        (a, b) => a.value.savedAt.isBefore(b.value.savedAt) ? a : b,
      );
      routes.remove(oldest.key);
    }
    await _store.write(
      CacheSnapshot(destinations: current.destinations, routes: routes),
    );
  }

  @override
  Future<void> clear() => _store.clear();

  String _key(String qrCode, String destinationId) =>
      CacheSnapshot.routeStorageKey(
        qrCode: qrCode,
        destinationId: destinationId,
      );

  Future<T?> _readSafely<T>(Future<T?> Function() action) async {
    try {
      return await action();
    } catch (error, stackTrace) {
      _store.logger.log(error, stackTrace, context: CacheSettings.logContext);
      return null;
    }
  }
}
