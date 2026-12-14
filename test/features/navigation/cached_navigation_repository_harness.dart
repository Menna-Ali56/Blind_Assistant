import 'dart:typed_data';

import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/network/api_client.dart';
import 'package:baseer/core/tasks/task_id_generator.dart';
import 'package:baseer/features/navigation/data/processors/navigation_cloud_processor.dart';
import 'package:baseer/features/navigation/data/remote/navigation_api.dart';
import 'package:baseer/features/navigation/data/repositories/cached_navigation_repository.dart';
import 'package:dio/dio.dart';

import '../../core/execution/fake_execution_environment.dart';
import '../../core/network/route_adapter.dart';
import 'fake_navigation_cache.dart';
import 'navigation_test_fixtures.dart';

/// Builds a cached navigation repository with controllable network replies
class RepositoryTestHarness {
  RepositoryTestHarness._({
    required this.environment,
    required this.cache,
    required this.repository,
  });

  factory RepositoryTestHarness({
    required HttpClientAdapter adapter,
    FakeExecutionEnvironment? environment,
    FakeNavigationCache? cache,
    DateTime? now,
  }) {
    final env = environment ?? FakeExecutionEnvironment();
    final store = cache ?? FakeNavigationCache();
    final dio = buildApiClient(baseUrl: '', ids: UuidV4Generator())
      ..httpClientAdapter = adapter;
    final repo = CachedNavigationRepository(
      processor: NavigationCloudProcessor(
        router: ExecutionRouter(env),
        api: NavigationApi(dio),
        errors: const ErrorHandler(),
      ),
      cache: store,
      now: () => now ?? NavigationTestFixtures.baseTime,
    );
    return RepositoryTestHarness._(
      environment: env,
      cache: store,
      repository: repo,
    );
  }

  final FakeExecutionEnvironment environment;
  final FakeNavigationCache cache;
  final CachedNavigationRepository repository;
}

class ThrowingAdapter implements HttpClientAdapter {
  ThrowingAdapter(this.errorType);

  final DioExceptionType errorType;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    throw DioException(requestOptions: options, type: errorType);
  }

  @override
  void close({bool force = false}) {}
}

RepositoryTestHarness routeHarness(
  Map<String, List<RouteReply>> replies, {
  FakeNavigationCache? cache,
  DateTime? now,
}) => RepositoryTestHarness(
  adapter: RouteAdapter(replies),
  cache: cache,
  now: now,
);
