import 'package:baseer/core/di/injector.dart';
import 'package:baseer/features/currency/flow/currency_flow.dart';
import 'package:baseer/features/home/domain/entities/home_quick_action.dart';
import 'package:baseer/features/home/presentation/widgets/quick_action_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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

  test('only the money card is a direct flow', () {
    final flows = homeQuickActions.where((action) => action.flow != null);
    expect(flows.map((action) => action.flow), [HomeFlow.currency]);
  });
}
