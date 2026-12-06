import 'package:baseer/core/navigation/app_destination.dart';
import 'package:baseer/core/navigation/router_factory.dart';
import 'package:baseer/core/network/server_address.dart';
import 'package:baseer/core/storage/in_memory_secure_store.dart';
import 'package:baseer/features/settings/server_address_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('debug redirect routes to settings until address is set', (
    tester,
  ) async {
    final address = ServerAddress(InMemorySecureStore(), defaultUrl: '');
    await address.load();
    addTearDown(address.dispose);
    var prompted = false;
    final router = buildRouter(
      (d) => Text('page ${d.name}'),
      extraRoutes: [
        GoRoute(path: settingsPath, builder: (_, _) => const Text('settings')),
      ],
      redirect: serverAddressRedirect(
        address,
        onRedirect: () => prompted = true,
      ),
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(router.state.matchedLocation, settingsPath);
    expect(prompted, isTrue);

    await address.save('http://192.168.1.20:3000');
    router.go(AppDestination.initial.path);
    await tester.pumpAndSettle();
    expect(router.state.matchedLocation, AppDestination.initial.path);
  });

  testWidgets('release redirect does not block home when address is empty', (
    tester,
  ) async {
    final address = ServerAddress(InMemorySecureStore(), defaultUrl: '');
    await address.load();
    addTearDown(address.dispose);
    var prompted = false;
    final router = buildRouter(
      (d) => Text('page ${d.name}'),
      extraRoutes: [
        GoRoute(path: settingsPath, builder: (_, _) => const Text('settings')),
      ],
      redirect: serverAddressRedirect(
        address,
        enabled: false,
        onRedirect: () => prompted = true,
      ),
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(router.state.matchedLocation, AppDestination.initial.path);
    expect(prompted, isFalse);
  });
}
