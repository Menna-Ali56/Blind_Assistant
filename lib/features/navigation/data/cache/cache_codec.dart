import 'dart:convert';

import '../../contracts/cached_destinations.dart';
import '../../contracts/cached_route.dart';
import '../../domain/entities/navigation_destination.dart';
import '../../domain/entities/navigation_route_result.dart';
import '../remote/navigation_constants.dart';
import 'cache_settings.dart';
import 'cache_snapshot.dart';

/// Encodes and decodes versioned navigation cache JSON safely
class CacheCodec {
  const CacheCodec();

  String encode(CacheSnapshot snapshot) {
    final routesJson = <String, Object?>{};
    for (final entry in snapshot.routes.entries) {
      routesJson[entry.key] = {
        CacheSettings.savedAtKey: entry.value.savedAt.toUtc().toIso8601String(),
        CacheSettings.routeKey: _encodeRoute(entry.value.route),
      };
    }
    final destinations = snapshot.destinations;
    return jsonEncode({
      CacheSettings.versionKey: CacheSettings.schemaVersion,
      CacheSettings.destinationsKey: destinations?.destinations
          .map(_encodeDestination)
          .toList(),
      CacheSettings.destinationsSavedAtKey: destinations?.savedAt
          .toUtc()
          .toIso8601String(),
      CacheSettings.routesKey: routesJson,
    });
  }

  CacheSnapshot? decode(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;
      if (decoded[CacheSettings.versionKey] != CacheSettings.schemaVersion) {
        return null;
      }
      final destinations = _decodeDestinations(decoded);
      final routes = _decodeRoutes(decoded[CacheSettings.routesKey]);
      if (routes == null) return null;
      return CacheSnapshot(destinations: destinations, routes: routes);
    } catch (_) {
      return null;
    }
  }

  Map<String, Object?> _encodeDestination(NavigationDestination item) => {
    NavigationConstants.idKey: item.id,
    NavigationConstants.nameKey: item.name,
  };

  Map<String, Object?> _encodeRoute(NavigationRouteResult route) => {
    NavigationConstants.startLocationKey: route.startLocation,
    NavigationConstants.targetDestinationKey: route.targetDestination,
    NavigationConstants.destinationIdKey: route.destinationId,
    NavigationConstants.estimatedDistanceMetersKey:
        route.estimatedDistanceMeters,
    NavigationConstants.totalStepsKey: route.totalSteps,
    NavigationConstants.voiceInstructionsKey: route.voiceInstructions,
  };

  CachedDestinations? _decodeDestinations(Map<String, Object?> json) {
    final rawList = json[CacheSettings.destinationsKey];
    final rawTime = json[CacheSettings.destinationsSavedAtKey];
    if (rawList == null && rawTime == null) return null;
    if (rawList is! List || rawTime is! String) throw const FormatException();
    final savedAt = DateTime.parse(rawTime);
    final items = rawList
        .map((e) => NavigationDestination.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return CachedDestinations(destinations: items, savedAt: savedAt);
  }

  Map<String, CachedRoute>? _decodeRoutes(Object? rawRoutes) {
    if (rawRoutes is! Map<String, Object?>) return null;
    final routes = <String, CachedRoute>{};
    for (final entry in rawRoutes.entries) {
      final item = entry.value;
      if (item is! Map<String, Object?>) return null;
      final savedAtRaw = item[CacheSettings.savedAtKey];
      final routeRaw = item[CacheSettings.routeKey];
      if (savedAtRaw is! String || routeRaw is! Map<String, Object?>) {
        return null;
      }
      routes[entry.key] = CachedRoute(
        route: NavigationRouteResult.fromJson(routeRaw),
        savedAt: DateTime.parse(savedAtRaw),
      );
    }
    return routes;
  }
}
