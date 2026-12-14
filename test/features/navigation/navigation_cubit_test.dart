import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/errors/failures/network_failure.dart';
import 'package:baseer/core/errors/result/result.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/features/navigation/flow/navigation_flow_settings.dart';
import 'package:baseer/features/navigation/flow/navigation_phrase.dart';
import 'package:baseer/features/navigation/flow/navigation_state.dart';
import 'package:baseer/features/navigation/texts/navigation_flow_texts_lookup.dart';
import 'package:flutter_test/flutter_test.dart';

import 'navigation_cubit_harness.dart';
import 'navigation_test_fixtures.dart';

void main() {
  final texts = navigationFlowTextsFor(AppLanguages.english);
  final destinations = NavigationTestFixtures.destinations();
  final route = NavigationTestFixtures.route();

  test(
    'happy path emits expected messages order metadata and arrives',
    () async {
      final harness = NavigationCubitHarness();
      addTearDown(harness.cubit.close);

      harness.cubit.start();
      await pumpEventQueue();
      expect(harness.cubit.state, isA<NavigationSelecting>());

      harness.cubit.chooseDestination(destinations.first);
      harness.cubit.startPointFound(NavigationTestFixtures.sampleQrCode);
      await pumpEventQueue();
      expect(harness.cubit.state, isA<NavigationGuiding>());

      for (var i = 0; i < route.voiceInstructions.length; i++) {
        harness.cubit.next();
      }
      expect(harness.cubit.state, NavigationArrived(route: route));

      final messages = harness.coordinator.submitted;
      expect(
        messages.every((m) => m.ownerId == NavigationFlowSettings.ownerId),
        isTrue,
      );
      expect(
        messages.every((m) => m.priority == OutputPriority.normal),
        isTrue,
      );
      final steps = messages
          .where((m) => m.key == NavigationFlowSettings.stepKey)
          .toList();
      expect(steps.length, route.voiceInstructions.length);
      expect(steps.every((m) => m.haptic == OutputHaptic.light), isTrue);
      expect(messages.last.text, contains(route.targetDestination));
      expect(messages.last.haptic, OutputHaptic.heavy);
    },
  );

  test('connection failure on cache miss speaks noSavedRoute', () async {
    final harness = NavigationCubitHarness();
    addTearDown(harness.cubit.close);
    harness.repository.destinationsResult = const ResultFailure(
      NetworkFailure(),
    );

    harness.cubit.start();
    await pumpEventQueue();
    expect(harness.cubit.state, isA<NavigationFailed>());
    expect(
      harness.coordinator.submitted.last.text,
      texts.phrases[NavigationPhrase.noSavedRoute],
    );
  });
}
