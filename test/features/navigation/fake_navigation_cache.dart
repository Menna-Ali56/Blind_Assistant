import 'package:baseer/features/navigation/contracts/cached_destinations.dart';
import 'package:baseer/features/navigation/contracts/cached_route.dart';
import 'package:baseer/features/navigation/contracts/navigation_cache.dart';
import 'package:baseer/features/navigation/domain/entities/navigation_destination.dart';
import 'package:baseer/features/navigation/domain/entities/navigation_route_result.dart';

import 'navigation_test_fixtures.dart';

/// In memory fake cache for navigation repository tests
class FakeNavigationCache implements NavigationCache {
  FakeNavigationCache({DateTime? savedAt})
    : defaultSavedAt = savedAt ?? NavigationTestFixtures.baseTime;

  final DateTime defaultSavedAt;
  CachedDestinations? destinationsEntry;
  final Map<String, CachedRoute> routeEntries = {};
  int readDestinationsCount = 0;
  int readRouteCount = 0;
  int writeDestinationsCount = 0;
  int writeRouteCount = 0;
  bool shouldThrowOnWrite = false;

  @override
  Future<CachedDestinations?> readDestinations() async {
    readDestinationsCount++;
    return destinationsEntry;
  }

  @override
  Future<void> writeDestinations(
    List<NavigationDestination> destinations,
  ) async {
    writeDestinationsCount++;
    if (shouldThrowOnWrite) throw StateError('disk write failed');
    destinationsEntry = CachedDestinations(
      destinations: destinations,
      savedAt: defaultSavedAt,
    );
  }

  @override
  Future<CachedRoute?> readRoute({
    required String qrCode,
    required String destinationId,
  }) async {
    readRouteCount++;
    return routeEntries['$qrCode|$destinationId'];
  }

  @override
  Future<void> writeRoute({
    required String qrCode,
    required String destinationId,
    required NavigationRouteResult route,
  }) async {
    writeRouteCount++;
    if (shouldThrowOnWrite) throw StateError('disk write failed');
    routeEntries['$qrCode|$destinationId'] = CachedRoute(
      route: route,
      savedAt: defaultSavedAt,
    );
  }

  @override
  Future<void> clear() async {
    destinationsEntry = null;
    routeEntries.clear();
  }
}
