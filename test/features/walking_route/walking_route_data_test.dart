import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/network/api_client.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:baseer/core/storage/in_memory_secure_store.dart';
import 'package:baseer/core/tasks/task_id_generator.dart';
import 'package:baseer/features/walking_route/data/cloud_walking_route_service.dart';
import 'package:baseer/features/walking_route/data/secure_saved_walk.dart';
import 'package:baseer/features/walking_route/domain/walk_place.dart';
import 'package:baseer/features/walking_route/domain/walk_route.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/execution/fake_execution_environment.dart';
import '../../core/network/route_adapter.dart';
import 'walk_support.dart';

void main() {
  late FakeExecutionEnvironment phone;
  late RouteAdapter adapter;

  CloudWalkingRouteService service(Map<String, List<RouteReply>> replies) {
    phone = FakeExecutionEnvironment();
    adapter = RouteAdapter(replies);
    return CloudWalkingRouteService(
      dio: buildApiClient(baseUrl: '', ids: UuidV4Generator())
        ..httpClientAdapter = adapter,
      router: ExecutionRouter(phone),
      errors: const ErrorHandler(),
      languageCode: () => 'ar',
      now: () => DateTime(2026, 12, 24, 10),
    );
  }

  test('a search and a plan follow the proposed contract', () async {
    final cloud = service({
      ApiPaths.walkPlaces: [
        RouteReply(200, {
          'success': true,
          'data': [park.toJson()],
        }),
      ],
      ApiPaths.walkRoute: [
        RouteReply(200, {
          'success': true,
          'data': {
            'steps': [for (final step in parkRoute().steps) step.toJson()],
          },
        }),
      ],
    });

    final places = await cloud.search('Park');
    final route = await cloud.plan(at(0), park);

    expect((places as ResultSuccess<List<WalkPlace>>).data, [park]);
    expect((route as ResultSuccess<WalkRoute>).data, parkRoute());
    expect(adapter.to(ApiPaths.walkPlaces).single.data, {'query': 'Park'});
    expect(adapter.to(ApiPaths.walkRoute).single.data, {
      'from': at(0).toJson(),
      'to': park.point.toJson(),
      'language': 'ar',
    });
  });

  test('nothing is sent without consent or the permission', () async {
    final cloud = service(const {});
    phone.consent = false;
    expect(await cloud.plan(at(0), park), isA<ResultFailure<WalkRoute>>());
    phone
      ..consent = true
      ..grantedPermissions = const {};
    expect(await cloud.plan(at(0), park), isA<ResultFailure<WalkRoute>>());
    expect(adapter.to(ApiPaths.walkRoute), isEmpty);
  });

  test('a route without steps is an error and not an empty walk', () async {
    final cloud = service({
      ApiPaths.walkRoute: [
        const RouteReply(200, {
          'success': true,
          'data': {'steps': <Object>[]},
        }),
      ],
    });
    expect(await cloud.plan(at(0), park), isA<ResultFailure<WalkRoute>>());
  });

  test('the saved route is read back and a broken one is ignored', () async {
    final store = InMemorySecureStore();
    final saved = SecureSavedWalk(store);
    final route = parkRoute(plannedAt: DateTime.utc(2026, 12, 24, 8));
    expect(await saved.read(), isNull);
    await saved.write(route);
    expect(await saved.read(), route);
    await store.write(SecureSavedWalk.storeKey, '{"steps":4}');
    expect(await saved.read(), isNull);
  });
}
