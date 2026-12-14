import '../domain/entities/navigation_destination.dart';
import '../domain/entities/navigation_route_result.dart';
import 'cached_destinations.dart';
import 'cached_route.dart';

abstract interface class NavigationCache {
  Future<CachedDestinations?> readDestinations();

  Future<void> writeDestinations(List<NavigationDestination> destinations);

  Future<CachedRoute?> readRoute({
    required String qrCode,
    required String destinationId,
  });

  Future<void> writeRoute({
    required String qrCode,
    required String destinationId,
    required NavigationRouteResult route,
  });

  Future<void> clear();
}
