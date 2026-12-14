import 'dart:io';

import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/features/navigation/contracts/cached_destinations.dart';
import 'package:baseer/features/navigation/contracts/cached_route.dart';
import 'package:baseer/features/navigation/contracts/navigation_cache.dart';
import 'package:baseer/features/navigation/contracts/route_outcome.dart';
import 'package:baseer/features/navigation/data/cache/file_navigation_cache.dart';
import 'package:baseer/features/navigation/data/repositories/cached_navigation_repository.dart';
import 'package:baseer/features/navigation/domain/entities/navigation_destination.dart';
import 'package:baseer/features/navigation/domain/entities/navigation_route_result.dart';
import 'package:flutter_test/flutter_test.dart';

import 'cached_navigation_repository_harness.dart';
import 'navigation_test_fixtures.dart';

class _RecordingErrorLogger extends ErrorLogger {
  final List<Object> errors = [];

  @override
  void log(
    Object error,
    StackTrace stackTrace, {
    String? context,
    String? code,
    Map<String, Object?> fields = const {},
  }) {
    errors.add(error);
  }
}

class _ThrowingReadCache implements NavigationCache {
  @override
  Future<CachedDestinations?> readDestinations() async =>
      throw const FileSystemException('read failed');

  @override
  Future<CachedRoute?> readRoute({
    required String qrCode,
    required String destinationId,
  }) async => throw const FileSystemException('read failed');

  @override
  Future<void> writeDestinations(
    List<NavigationDestination> destinations,
  ) async {}

  @override
  Future<void> writeRoute({
    required String qrCode,
    required String destinationId,
    required NavigationRouteResult route,
  }) async {}

  @override
  Future<void> clear() async {}
}

void main() {
  test('file cache logs io errors on read and returns cache miss', () async {
    final logger = _RecordingErrorLogger();
    final cache = FileNavigationCache(
      directory: () async => throw const FileSystemException('denied'),
      logger: logger,
    );

    expect(await cache.readDestinations(), isNull);
    expect(
      await cache.readRoute(
        qrCode: NavigationTestFixtures.sampleQrCode,
        destinationId: NavigationTestFixtures.route().destinationId,
      ),
      isNull,
    );
    expect(logger.errors.length, 2);
  });

  test(
    'repository treats throwing cache read as miss and logs error',
    () async {
      final logger = _RecordingErrorLogger();
      final base = routeHarness({})..environment.isOnline = false;
      final repo = CachedNavigationRepository(
        processor: base.repository.processor,
        cache: _ThrowingReadCache(),
        logger: logger,
      );

      final result = await repo.route(
        qrCode: NavigationTestFixtures.sampleQrCode,
        destinationId: NavigationTestFixtures.route().destinationId,
      );
      expect(result, isA<ResultFailure<RouteOutcome>>());
      expect(logger.errors, hasLength(1));
    },
  );
}
