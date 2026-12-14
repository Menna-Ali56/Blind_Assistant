import 'dart:io';

import 'package:baseer/features/navigation/data/cache/cache_settings.dart';
import 'package:baseer/features/navigation/data/cache/file_navigation_cache.dart';
import 'package:flutter_test/flutter_test.dart';

import 'navigation_test_fixtures.dart';

Future<(Directory, FileNavigationCache)> _createCache({
  int maxRoutes = 2,
  DateTime Function()? now,
}) async {
  final dir = await Directory.systemTemp.createTemp('nav_cache_test');
  addTearDown(() async {
    if (dir.existsSync()) await dir.delete(recursive: true);
  });
  return (
    dir,
    FileNavigationCache(
      directory: () async => dir,
      maxRoutes: maxRoutes,
      now: now,
    ),
  );
}

void main() {
  test('writes and reads entries without leaving temp file', () async {
    final (dir, cache) = await _createCache(
      now: () => NavigationTestFixtures.baseTime,
    );
    final destinations = NavigationTestFixtures.destinations();
    final route = NavigationTestFixtures.route();
    await cache.writeDestinations(destinations);
    await cache.writeRoute(
      qrCode: NavigationTestFixtures.sampleQrCode,
      destinationId: route.destinationId,
      route: route,
    );

    expect((await cache.readDestinations())?.destinations, destinations);
    final cached = await cache.readRoute(
      qrCode: NavigationTestFixtures.sampleQrCode,
      destinationId: route.destinationId,
    );
    expect(cached?.route, route);
    final temp = File(
      '${dir.path}/${CacheSettings.fileName}${CacheSettings.tempSuffix}',
    );
    expect(temp.existsSync(), isFalse);
  });

  test('removes corrupt file and clear deletes persisted cache', () async {
    final (dir, cache) = await _createCache();
    final file = File('${dir.path}/${CacheSettings.fileName}');
    await file.writeAsString('{broken');
    expect(await cache.readDestinations(), isNull);
    expect(file.existsSync(), isFalse);

    await cache.writeDestinations(NavigationTestFixtures.destinations());
    await cache.clear();
    expect(await cache.readDestinations(), isNull);
    expect(file.existsSync(), isFalse);
  });

  test('evicts oldest route when max saved routes is exceeded', () async {
    var tick = NavigationTestFixtures.baseTime;
    final (_, cache) = await _createCache(maxRoutes: 2, now: () => tick);
    final route = NavigationTestFixtures.route();
    final id = route.destinationId;
    final codes = [
      NavigationTestFixtures.sampleQrCode,
      NavigationTestFixtures.secondQrCode,
      NavigationTestFixtures.thirdQrCode,
    ];
    for (final code in codes) {
      await cache.writeRoute(qrCode: code, destinationId: id, route: route);
      tick = tick.add(const Duration(minutes: 1));
    }
    expect(await cache.readRoute(qrCode: codes[0], destinationId: id), isNull);
    expect(
      await cache.readRoute(qrCode: codes[2], destinationId: id),
      isNotNull,
    );
  });
}
