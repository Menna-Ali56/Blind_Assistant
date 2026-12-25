import 'package:baseer/core/errors/failures/network_failure.dart';
import 'package:baseer/core/errors/failures/not_ready_failure.dart';
import 'package:baseer/features/walking_route/flow/walk_tracker.dart';
import 'package:baseer/features/walking_route/presentation/texts/walking_route_texts_lookup.dart';
import 'package:baseer/features/walking_route/presentation/walking_route_state.dart';
import 'package:baseer/features/walking_route/presentation/widgets/walking_route_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../app/screen_checks.dart';
import 'walk_support.dart';

void main() {
  final states = <String, (WalkingRouteState, String)>{
    'not ready': (
      const WalkingRouteState(
        stage: WalkStage.notReady,
        failure: NotReadyFailure(),
      ),
      'This feature is not available yet.',
    ),
    'asking': (const WalkingRouteState(), 'Search'),
    'searching': (
      const WalkingRouteState(stage: WalkStage.searching),
      'Stop the directions',
    ),
    'choosing': (
      WalkingRouteState(stage: WalkStage.choosing, places: [park]),
      'Park',
    ),
    'guiding': (
      WalkingRouteState(
        stage: WalkStage.guiding,
        route: parkRoute(),
        metersLeft: 40,
      ),
      'About 40 metres left',
    ),
    'weak signal': (
      WalkingRouteState(
        stage: WalkStage.guiding,
        route: parkRoute(),
        trouble: WalkTrouble.weakSignal,
      ),
      'Plan a new route',
    ),
    'arrived': (
      WalkingRouteState(stage: WalkStage.arrived, route: parkRoute()),
      'You are near Park.',
    ),
    'offline with a saved route': (
      WalkingRouteState(
        stage: WalkStage.failed,
        failure: const NetworkFailure(),
        saved: parkRoute(),
      ),
      'Use the saved route to Park',
    ),
    'offline': (
      const WalkingRouteState(
        stage: WalkStage.failed,
        failure: NetworkFailure(),
      ),
      'Try again',
    ),
  };

  for (final MapEntry(key: name, value: (state, text)) in states.entries) {
    for (final language in ['ar', 'en']) {
      testWidgets('$name fits a small phone in $language with large text', (
        tester,
      ) async {
        tester.view
          ..physicalSize = const Size(320, 568)
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final setup = WalkSetup();
        addTearDown(setup.cubit.close);
        final place = TextEditingController();
        addTearDown(place.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: BlocProvider.value(
                value: setup.cubit,
                child: WalkingRouteBody(
                  texts: walkingRouteTextsFor(language),
                  state: state,
                  place: place,
                  languageCode: language,
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(cutTexts(tester), isEmpty);
        if (language == 'en') expect(find.text(text), findsOneWidget);
      });
    }
  }
}
