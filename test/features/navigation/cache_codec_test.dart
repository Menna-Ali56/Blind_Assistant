import 'dart:convert';

import 'package:baseer/features/navigation/contracts/cached_destinations.dart';
import 'package:baseer/features/navigation/contracts/cached_route.dart';
import 'package:baseer/features/navigation/data/cache/cache_codec.dart';
import 'package:baseer/features/navigation/data/cache/cache_settings.dart';
import 'package:baseer/features/navigation/data/cache/cache_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

import 'navigation_test_fixtures.dart';

void main() {
  const codec = CacheCodec();
  final destinations = NavigationTestFixtures.destinations();
  final route = NavigationTestFixtures.route();

  test('encodes and decodes destinations and routes round trip', () {
    final key = '${NavigationTestFixtures.sampleQrCode}|${route.destinationId}';
    final snapshot = CacheSnapshot(
      destinations: CachedDestinations(
        destinations: destinations,
        savedAt: NavigationTestFixtures.baseTime,
      ),
      routes: {
        key: CachedRoute(
          route: route,
          savedAt: NavigationTestFixtures.baseTime,
        ),
      },
    );
    final decoded = codec.decode(codec.encode(snapshot));
    expect(decoded, isNotNull);
    expect(decoded!.destinations!.destinations, destinations);
    expect(decoded.routes[key]!.route, route);
    expect(decoded.routes[key]!.savedAt, NavigationTestFixtures.baseTime);
  });

  test('returns null for corrupt json', () {
    expect(codec.decode('{not valid json'), isNull);
  });

  test('returns null for wrong schema version', () {
    final raw = jsonEncode({
      CacheSettings.versionKey: CacheSettings.schemaVersion + 1,
      CacheSettings.routesKey: <String, Object?>{},
    });
    expect(codec.decode(raw), isNull);
  });

  test('returns null when required route fields are missing', () {
    final raw = jsonEncode({
      CacheSettings.versionKey: CacheSettings.schemaVersion,
      CacheSettings.routesKey: {
        NavigationTestFixtures.sampleQrCode: {
          CacheSettings.savedAtKey: NavigationTestFixtures.baseTime
              .toIso8601String(),
        },
      },
    });
    expect(codec.decode(raw), isNull);
  });
}
