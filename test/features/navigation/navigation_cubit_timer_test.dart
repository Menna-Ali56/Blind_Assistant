import 'package:baseer/features/navigation/flow/navigation_flow_settings.dart';
import 'package:baseer/features/navigation/flow/navigation_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'navigation_cubit_harness.dart';
import 'navigation_test_fixtures.dart';

void main() {
  final destinations = NavigationTestFixtures.destinations();

  testWidgets('reminder timer fires on interval and cancel stops speech', (
    tester,
  ) async {
    final harness = NavigationCubitHarness();
    addTearDown(harness.cubit.close);

    harness.cubit.start();
    await tester.pump();
    harness.cubit.chooseDestination(destinations.first);
    harness.cubit.startPointFound(NavigationTestFixtures.sampleQrCode);
    await tester.pump();

    final beforeCount = harness.coordinator.submitted.length;
    await tester.pump(NavigationFlowSettings.reminderInterval);
    expect(harness.coordinator.submitted.length, beforeCount + 1);
    expect((harness.cubit.state as NavigationGuiding).reminders, 1);

    harness.cubit.cancel();
    expect(harness.cubit.state, const NavigationIdle());
    expect(
      harness.coordinator.cancelledOwners,
      contains(NavigationFlowSettings.ownerId),
    );
    final afterCancel = harness.coordinator.submitted.length;
    await tester.pump(NavigationFlowSettings.reminderInterval);
    expect(harness.coordinator.submitted.length, afterCancel);
  });

  testWidgets('close cancels active reminder timer and speech owner', (
    tester,
  ) async {
    final harness = NavigationCubitHarness();
    harness.cubit.start();
    await tester.pump();
    harness.cubit.chooseDestination(destinations.first);
    harness.cubit.startPointFound(NavigationTestFixtures.sampleQrCode);
    await tester.pump();

    final beforeClose = harness.coordinator.submitted.length;
    await harness.cubit.close();
    expect(
      harness.coordinator.cancelledOwners,
      contains(NavigationFlowSettings.ownerId),
    );
    await tester.pump(NavigationFlowSettings.reminderInterval);
    expect(harness.coordinator.submitted.length, beforeClose);
  });
}
