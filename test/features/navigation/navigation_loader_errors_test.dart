import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/errors/failures/api_failure.dart';
import 'package:baseer/core/errors/failures/failure.dart';
import 'package:baseer/core/errors/failures/network_failure.dart';
import 'package:baseer/core/errors/result/result.dart';
import 'package:baseer/features/navigation/flow/navigation_flow_settings.dart';
import 'package:baseer/features/navigation/flow/navigation_phrase.dart';
import 'package:baseer/features/navigation/flow/navigation_state.dart';
import 'package:baseer/features/navigation/texts/navigation_flow_texts_lookup.dart';
import 'package:flutter_test/flutter_test.dart';

import 'navigation_cubit_harness.dart';
import 'navigation_test_fixtures.dart';

void main() {
  final texts = navigationFlowTextsFor(AppLanguages.english);
  final dest = NavigationTestFixtures.destinations().first;

  test(
    'server error route failed reports route_failed not noSavedRoute',
    () async {
      final harness = NavigationCubitHarness();
      final reported = <Failure>[];
      final sub = harness.supervisor.reports.listen(
        (r) => reported.add(r.failure),
      );
      addTearDown(() async {
        await sub.cancel();
        await harness.cubit.close();
      });

      harness.repository.routeResult = ResultFailure(
        ApiFailure.fromCode(
          NavigationFlowSettings.routeFailedCode,
          statusCode: 500,
        ),
      );
      harness.cubit.start();
      await pumpEventQueue();
      harness.cubit.chooseDestination(dest);
      harness.cubit.startPointFound(NavigationTestFixtures.sampleQrCode);
      await pumpEventQueue();

      expect(harness.cubit.state, isA<NavigationFailed>());
      expect(reported.single.messageKey, 'route_failed');
      expect(
        harness.coordinator.submitted.map((m) => m.text),
        isNot(contains(texts.phrases[NavigationPhrase.noSavedRoute])),
      );
    },
  );

  test(
    'network failure speaks noSavedRoute without supervisor report',
    () async {
      final harness = NavigationCubitHarness();
      final reported = <Failure>[];
      final sub = harness.supervisor.reports.listen(
        (r) => reported.add(r.failure),
      );
      addTearDown(() async {
        await sub.cancel();
        await harness.cubit.close();
      });

      harness.repository.destinationsResult = const ResultFailure(
        NetworkFailure(),
      );
      harness.cubit.start();
      await pumpEventQueue();

      expect(reported, isEmpty);
      expect(
        harness.coordinator.submitted.last.text,
        texts.phrases[NavigationPhrase.noSavedRoute],
      );
    },
  );
}
