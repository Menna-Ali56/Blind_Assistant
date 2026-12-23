import 'package:baseer/core/errors/failures/network_failure.dart';
import 'package:baseer/features/scene_description/presentation/cubit/scene_description_cubit.dart';
import 'package:baseer/features/scene_description/presentation/pages/scene_description_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../currency/currency_flow_harness.dart';
import 'scene_test_support.dart';

void main() {
  group('page', () {
    Future<SceneDescriptionCubit> show(WidgetTester tester, Setup setup) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: setup.cubit,
            child: const SceneDescriptionPage(autoStart: false),
          ),
        ),
      );
      return setup.cubit;
    }

    testWidgets('waits with a describe button', (tester) async {
      await show(tester, Setup());

      expect(find.text('Describe scene'), findsOneWidget);
    });

    testWidgets('shows the description and the objects', (tester) async {
      final setup = Setup(photos: [photo], reads: [sampleScene]);
      final cubit = await show(tester, setup);

      await tester.runAsync(cubit.describe);
      await tester.pump();

      expect(find.text('A kitchen with a table'), findsOneWidget);
      expect(find.text('table'), findsOneWidget);
      expect(find.text('Describe another scene'), findsOneWidget);
      final live = find.semantics.byPredicate(
        (node) => node.flagsCollection.isLiveRegion,
      );
      expect(live.evaluate(), isEmpty);
    });

    testWidgets('shows an error with a retry button', (tester) async {
      final setup = Setup(photos: [photo], reads: [const NetworkFailure()]);
      final cubit = await show(tester, setup);

      await tester.runAsync(cubit.describe);
      await tester.pump();

      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Describe scene'), findsNothing);
    });
  });
}
