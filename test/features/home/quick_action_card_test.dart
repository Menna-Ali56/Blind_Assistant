import 'package:baseer/core/di/injector.dart';
import 'package:baseer/features/currency/flow/currency_flow.dart';
import 'package:baseer/features/home/domain/entities/home_quick_action.dart';
import 'package:baseer/features/home/presentation/widgets/quick_action_card.dart';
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

  test('only the money and describe cards start a feature directly', () {
    final flows = homeQuickActions.where((action) => action.flow != null);
    expect(flows.map((action) => action.flow), [
      HomeFlow.currency,
      HomeFlow.sceneDescription,
    ]);
  });
}
