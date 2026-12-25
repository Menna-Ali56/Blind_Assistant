import 'package:baseer/core/di/injector.dart';
import 'package:baseer/features/currency/flow/currency_flow.dart';
import 'package:baseer/features/home/domain/entities/home_quick_action.dart';
import 'package:baseer/features/home/presentation/widgets/quick_action_card.dart';
import 'package:baseer/features/navigation/navigation_route.dart';
import 'package:baseer/features/scene_description/scene_description_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../currency/currency_flow_harness.dart';

void main() {
  tearDown(resetDependencies);

  testWidgets('the money card starts the currency flow', (tester) async {
    final harness = CurrencyFlowHarness(photos: [null]);
    sl.registerSingleton<CurrencyFlow>(harness.flow);
    final money = homeQuickActions.firstWhere(
      (action) => action.flow == HomeFlow.currency,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: QuickActionCard(action: money)),
      ),
    );
    await tester.tap(find.byType(QuickActionCard));
    await tester.pump();

    expect(harness.source.captures, 1);
  });

  testWidgets('the describe card opens the scene description screen', (
    tester,
  ) async {
    final scene = homeQuickActions.firstWhere(
      (action) => action.flow == HomeFlow.sceneDescription,
    );
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) =>
              Scaffold(body: QuickActionCard(action: scene)),
        ),
        GoRoute(
          path: sceneDescriptionPath,
          builder: (context, state) => const Text('scene screen'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.byType(QuickActionCard));
    await tester.pumpAndSettle();

    expect(find.text('scene screen'), findsOneWidget);
  });

  testWidgets('the indoor navigation card opens the navigation screen', (
    tester,
  ) async {
    final indoor = homeQuickActions.firstWhere(
      (action) => action.flow == HomeFlow.indoorNavigation,
    );
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) =>
              Scaffold(body: QuickActionCard(action: indoor)),
        ),
        GoRoute(
          path: navigationPath,
          builder: (context, state) => const Text('navigation screen'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.byType(QuickActionCard));
    await tester.pumpAndSettle();

    expect(find.text('navigation screen'), findsOneWidget);
  });

  test('the cards of the camera and the routes start flows', () {
    final flows = homeQuickActions.where((action) => action.flow != null);
    expect(flows.map((action) => action.flow), [
      HomeFlow.currency,
      HomeFlow.sceneDescription,
      HomeFlow.obstacles,
      HomeFlow.indoorNavigation,
      HomeFlow.walkingRoute,
    ]);
  });

  testWidgets('a card without its service says it is not available', (
    tester,
  ) async {
    final walk = homeQuickActions.firstWhere(
      (action) => action.card == HomeCard.walkTo,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: QuickActionCard(action: walk)),
      ),
    );

    expect(find.text('Not available yet'), findsOneWidget);
    expect(find.text('Spoken steps for a walk outside'), findsNothing);
  });
}
