import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:baseer/features/navigation/contracts/destinations_outcome.dart';
import 'package:baseer/features/navigation/contracts/route_outcome.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/network/contract_files.dart';
import '../../core/network/route_adapter.dart';
import 'cached_navigation_repository_harness.dart';
import 'fake_navigation_cache.dart';
import 'navigation_test_fixtures.dart';

void main() {
  final route = NavigationTestFixtures.route();
  final destinations = NavigationTestFixtures.destinations();
  const qr = NavigationTestFixtures.sampleQrCode;

  test('cache miss returns the original failure', () async {
    final harness = routeHarness({}, cache: FakeNavigationCache())
      ..environment.isOnline = false;
    final res = await harness.repository.route(
      qrCode: qr,
      destinationId: route.destinationId,
    );
    expect(
      (res as ResultFailure<RouteOutcome>).failure,
      isA<ExecutionFailure>(),
    );
  });

  test(
    'domain errors consent missing and permission missing skip cache',
    () async {
      final cache = FakeNavigationCache();
      await cache.writeDestinations(destinations);
      await cache.writeRoute(
        qrCode: qr,
        destinationId: route.destinationId,
        route: route,
      );

      final domain = routeHarness({
        ApiPaths.navigationRoute: [
          RouteReply(422, readNamedFixture('error', 'ERR_QR_NOT_FOUND')),
          RouteReply(422, readNamedFixture('error', 'ERR_INVALID_QR_CODE')),
          RouteReply(
            404,
            readNamedFixture('error', 'ERR_DESTINATION_NOT_FOUND'),
          ),
        ],
      }, cache: cache);
      for (var i = 0; i < 3; i++) {
        final res = await domain.repository.route(
          qrCode: qr,
          destinationId: route.destinationId,
        );
        expect(res, isA<ResultFailure<RouteOutcome>>());
      }
      expect(cache.readRouteCount, 0);

      final noConsent = routeHarness({}, cache: cache)
        ..environment.consent = false;
      expect(
        await noConsent.repository.destinations(),
        isA<ResultFailure<DestinationsOutcome>>(),
      );
      final noPerm = routeHarness({}, cache: cache)
        ..environment.grantedPermissions = const {};
      expect(
        await noPerm.repository.destinations(),
        isA<ResultFailure<DestinationsOutcome>>(),
      );
      expect(cache.readDestinationsCount, 0);
    },
  );
}
