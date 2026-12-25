import 'package:baseer/core/errors/failures/network_failure.dart';
import 'package:baseer/core/errors/failures/server_failure.dart';
import 'package:baseer/core/errors/result/result.dart';
import 'package:baseer/features/navigation/contracts/navigation_controller.dart';
import 'package:baseer/features/walking_route/flow/walk_tracker.dart';
import 'package:baseer/features/walking_route/presentation/walking_route_controller.dart';
import 'package:baseer/features/walking_route/presentation/walking_route_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'walk_support.dart';

void main() {
  late WalkSetup setup;
  setUp(() => setup = WalkSetup());
  tearDown(() => setup.cubit.close());

  test('without a service it says so and asks for nothing', () async {
    setup.service.isReady = false;
    setup.cubit.open();
    await setup.settle();

    expect(setup.cubit.state.stage, WalkStage.notReady);
    expect(setup.said('This feature is not available yet.'), isTrue);
    expect(setup.failures, isEmpty);
    expect(setup.asked, 0);
  });

  test('a whole walk is told step by step to the end', () async {
    await setup.startWalk();

    expect(setup.asked, 1);
    expect(setup.service.plannedFrom.single, at(0));
    expect(setup.store.route, parkRoute());
    expect(setup.said('Keep using your cane'), isTrue);
    expect(setup.said('Not verified, from OpenStreetMap'), isTrue);

    await setup.send(here(75));
    expect(setup.said('In about 25 metres. Turn right.'), isTrue);
    await setup.send(here(95));
    await setup.send(here(100, east: 95));

    expect(setup.cubit.state.stage, WalkStage.arrived);
    expect(setup.said('You are near Park.'), isTrue);
    expect(setup.positions.events.hasListener, isFalse);
  });

  test('a lost position is said once and the steps wait', () async {
    await setup.startWalk();
    await setup.send(here(90, accuracy: 80));
    await setup.send(here(95, accuracy: 80));

    expect(setup.timesSaid('location is not certain'), 1);
    expect(setup.cubit.state.trouble, WalkTrouble.weakSignal);
    expect(setup.said('Turn right. Then'), isFalse);
  });

  test('no internet offers the saved route and says its age', () async {
    setup.store.route = parkRoute();
    setup.service.found = const ResultFailure(NetworkFailure());
    await setup.cubit.search('Park');
    await setup.settle();
    expect(setup.cubit.state.saved, parkRoute());

    setup.cubit.useSaved();
    await setup.settle();
    expect(setup.cubit.state.stage, WalkStage.guiding);
    expect(setup.said('planned 30 minutes ago'), isTrue);
  });

  test('losing the internet on the way says the age of the route', () async {
    await setup.startWalk();
    setup.online.add(false);
    await setup.settle();

    expect(setup.said('planned 30 minutes ago'), isTrue);
    expect(setup.cubit.state.stage, WalkStage.guiding);
  });

  test('a refusal of the server offers no old route', () async {
    setup.store.route = parkRoute();
    setup.service.found = const ResultFailure(ServerFailure(statusCode: 400));
    await setup.cubit.search('Park');
    await setup.settle();

    expect(setup.cubit.state.stage, WalkStage.failed);
    expect(setup.cubit.state.saved, isNull);
  });

  test('no position ends with a clear error and can be tried again', () async {
    await setup.cubit.search('Park');
    await setup.cubit.choose(park);
    await setup.settle();

    expect(setup.failures, contains('location'));
    expect(setup.service.plannedFrom, isEmpty);
  });

  test('the guidance commands steer the walk', () async {
    final voice = WalkingRouteController(setup.cubit);
    await setup.cubit.search('Park');
    expect(voice.status, NavigationStatus.selecting);
    expect(voice.pickDestination(2), isFalse);
    expect(voice.pickDestination(1), isTrue);
    await setup.settle();
    await setup.send(here(0));
    expect(voice.status, NavigationStatus.guiding);

    voice.repeat();
    await setup.settle();
    expect(setup.timesSaid('Go straight. Then'), 2);
    voice.cancel();
    await setup.settle();
    expect(voice.status, NavigationStatus.idle);
    expect(setup.said('The directions are stopped.'), isTrue);
  });
}
