import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/network/api_client.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:baseer/core/tasks/task_id_generator.dart';
import 'package:baseer/features/navigation/data/processors/navigation_cloud_processor.dart';
import 'package:baseer/features/navigation/data/remote/navigation_api.dart';
import 'package:baseer/features/navigation/data/remote/navigation_constants.dart';
import 'package:baseer/features/navigation/domain/entities/navigation_destination.dart';
import 'package:baseer/features/navigation/domain/entities/navigation_route_result.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/execution/fake_execution_environment.dart';
import '../../core/network/contract_files.dart';
import '../../core/network/route_adapter.dart';

void main() {
  test(
    'calls navigation endpoints, parses fixtures, and maps errors',
    () async {
      final adapter = RouteAdapter({
        ApiPaths.navigationDestinations: [
          RouteReply(
            200,
            readNamedFixture('success', 'navigation_destinations'),
          ),
        ],
        ApiPaths.navigationRoute: [
          RouteReply(200, readNamedFixture('success', 'navigation_route')),
          RouteReply(422, readNamedFixture('error', 'ERR_QR_NOT_FOUND')),
          RouteReply(422, readNamedFixture('error', 'ERR_INVALID_QR_CODE')),
          RouteReply(
            404,
            readNamedFixture('error', 'ERR_DESTINATION_NOT_FOUND'),
          ),
          RouteReply(
            500,
            readNamedFixture('error', 'ERR_ROUTE_CALCULATION_FAILED'),
          ),
        ],
      });
      final dio = buildApiClient(baseUrl: '', ids: UuidV4Generator())
        ..httpClientAdapter = adapter;
      final env = FakeExecutionEnvironment();
      final proc = NavigationCloudProcessor(
        router: ExecutionRouter(env),
        api: NavigationApi(dio),
        errors: const ErrorHandler(),
      );

      final dests = await proc.destinations();
      expect(dests, isA<ResultSuccess<List<NavigationDestination>>>());
      expect(
        (dests as ResultSuccess<List<NavigationDestination>>).data.length,
        5,
      );

      final route = await proc.calculateRoute(
        currentQrCode: 'QR_ENTRANCE_01',
        destinationId: 'dept-affairs',
      );
      expect(
        (route as ResultSuccess<NavigationRouteResult>).data.totalSteps,
        3,
      );
      expect(adapter.to(ApiPaths.navigationRoute).single.data, {
        NavigationConstants.currentQrCodeKey: 'QR_ENTRANCE_01',
        NavigationConstants.destinationIdKey: 'dept-affairs',
      });

      for (final key in [
        'qr_not_found',
        'qr_invalid',
        'destination_not_found',
        'route_failed',
      ]) {
        final err = await proc.calculateRoute(
          currentQrCode: 'bad',
          destinationId: 'bad',
        );
        expect(((err as ResultFailure).failure as ApiFailure).messageKey, key);
      }

      env.isOnline = false;
      final offline = await proc.destinations();
      expect(
        ((offline as ResultFailure).failure as ExecutionFailure).reason,
        UnavailableReason.offline,
      );
    },
  );
}
