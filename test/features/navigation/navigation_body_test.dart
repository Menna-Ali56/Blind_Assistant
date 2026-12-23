import 'package:baseer/features/navigation/presentation/cubit/navigation_cubit.dart';
import 'package:baseer/features/navigation/presentation/texts/navigation_page_texts_lookup.dart';
import 'package:baseer/features/navigation/presentation/widgets/navigation_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'navigation_cubit_harness.dart';
import 'navigation_test_fixtures.dart';

void main() {
  testWidgets('a step is on the screen once and is not a live region', (
    tester,
  ) async {
    final harness = NavigationCubitHarness();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<NavigationCubit>.value(
            value: harness.cubit,
            child: NavigationBody(
              texts: navigationPageTextsFor('en'),
              languageCode: 'en',
              onScan: () {},
            ),
          ),
        ),
      ),
    );
    harness.cubit.start();
    await tester.pump();
    harness.cubit.chooseDestination(
      NavigationTestFixtures.destinations().first,
    );
    harness.cubit.startPointFound(NavigationTestFixtures.sampleQrCode);
    await tester.pumpAndSettle();

    final step = NavigationTestFixtures.route().voiceInstructions.first;
    expect(find.textContaining(step), findsOneWidget);
    final live = find.semantics.byPredicate(
      (node) => node.flagsCollection.isLiveRegion,
    );
    expect(live.evaluate(), isEmpty);
    harness.cubit.cancel();
    await tester.pump();
    addTearDown(harness.cubit.close);
  });
}
