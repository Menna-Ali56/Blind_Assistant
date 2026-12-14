import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:baseer/features/navigation/contracts/destinations_outcome.dart';
import 'package:baseer/features/navigation/contracts/navigation_source.dart';
import 'package:baseer/features/navigation/contracts/route_outcome.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/network/contract_files.dart';
import '../../core/network/route_adapter.dart';
import 'cached_navigation_repository_harness.dart';
import 'fake_navigation_cache.dart';
import 'navigation_test_fixtures.dart';

void main() {
  final route = NavigationTestFixtures.route();
  final id = route.destinationId;
  const qr = NavigationTestFixtures.sampleQrCode;

  test(
    'online success writes cache ignores cache and survives write error',
    () async {
      final cache = FakeNavigationCache()..shouldThrowOnWrite = true;
      final harness = routeHarness({
        ApiPaths.navigationDestinations: [
          RouteReply(
            200,
            readNamedFixture('success', 'navigation_destinations'),
          ),
        ],
        ApiPaths.navigationRoute: [
          RouteReply(200, readNamedFixture('success', 'navigation_route')),
        ],
      }, cache: cache);

      final dests = await harness.repository.destinations();
      final res = await harness.repository.route(qrCode: qr, destinationId: id);
      expect(
        (dests as ResultSuccess<DestinationsOutcome>).data.source,
        NavigationSource.cloud,
      );
      expect(
        (res as ResultSuccess<RouteOutcome>).data.source,
        NavigationSource.cloud,
      );
      expect(cache.readDestinationsCount, 0);
      expect(cache.readRouteCount, 0);
      expect(cache.writeDestinationsCount, 1);
      expect(cache.writeRouteCount, 1);
    },
  );

  test(
    'network timeout offline and server errors fall back with stale flag',
    () async {
      final cache = FakeNavigationCache(
        savedAt: NavigationTestFixtures.staleTime,
      );
      await cache.writeRoute(qrCode: qr, destinationId: id, route: route);

      final harnesses = [
        RepositoryTestHarness(
          adapter: ThrowingAdapter(DioExceptionType.connectionError),
          cache: cache,
        ),
        RepositoryTestHarness(
          adapter: ThrowingAdapter(DioExceptionType.connectionTimeout),
          cache: cache,
        ),
        routeHarness({}, cache: cache)..environment.isOnline = false,
        routeHarness({
          ApiPaths.navigationRoute: [
            RouteReply(
              503,
              readNamedFixture('error', 'ERR_SERVICE_UNAVAILABLE'),
            ),
          ],
        }, cache: cache),
      ];
      for (final harness in harnesses) {
        final res = await harness.repository.route(
          qrCode: qr,
          destinationId: id,
        );
        final data = (res as ResultSuccess<RouteOutcome>).data;
        expect(data.source, NavigationSource.cache);
        expect(data.isStale, isTrue);
      }
    },
  );
}
