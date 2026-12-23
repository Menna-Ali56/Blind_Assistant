import 'dart:async';

import 'package:baseer/core/errors/result/result.dart';
import 'package:baseer/core/errors/supervisors/error_supervisor.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/features/walking_route/contracts/saved_walk.dart';
import 'package:baseer/features/walking_route/contracts/walk_positions.dart';
import 'package:baseer/features/walking_route/contracts/walking_route_service.dart';
import 'package:baseer/features/walking_route/domain/walk_place.dart';
import 'package:baseer/features/walking_route/domain/walk_point.dart';
import 'package:baseer/features/walking_route/domain/walk_position.dart';
import 'package:baseer/features/walking_route/domain/walk_route.dart';
import 'package:baseer/features/walking_route/presentation/walking_route_cubit.dart';
import 'package:baseer/features/walking_route/presentation/walking_route_voice.dart';

import '../currency/currency_flow_harness.dart';

/// A point this many metres north and east of an open field
WalkPoint at(double north, [double east = 0]) =>
    WalkPoint(north / 111195, east / 111195);

WalkPosition here(double north, {double east = 0, double accuracy = 5}) =>
    WalkPosition(point: at(north, east), accuracyMeters: accuracy);

final park = WalkPlace(name: 'Park', point: at(100, 100));

WalkRoute parkRoute({DateTime? plannedAt}) => WalkRoute(
  place: park,
  plannedAt: plannedAt ?? DateTime(2026, 12, 24, 10),
  steps: [
    WalkStep(
      instruction: 'Go straight',
      meters: 100,
      end: at(100),
      source: 'OpenStreetMap',
      isVerified: false,
    ),
    WalkStep(
      instruction: 'Turn right',
      meters: 100,
      end: at(100, 100),
      source: 'OpenStreetMap',
      isVerified: true,
    ),
  ],
);

class FakePositions implements WalkPositions {
  final StreamController<WalkPosition> events = StreamController.broadcast();

  @override
  Stream<WalkPosition> watch() => events.stream;
}

class FakeWalkService implements WalkingRouteService {
  Result<List<WalkPlace>> found = ResultSuccess([park]);
  Result<WalkRoute> planned = ResultSuccess(parkRoute());
  final List<String> searched = [];
  final List<WalkPoint> plannedFrom = [];

  @override
  bool isReady = true;

  @override
  Future<Result<List<WalkPlace>>> search(
    String text, {
    TaskCancelToken? cancel,
  }) async {
    searched.add(text);
    return found;
  }

  @override
  Future<Result<WalkRoute>> plan(
    WalkPoint from,
    WalkPlace to, {
    TaskCancelToken? cancel,
  }) async {
    plannedFrom.add(from);
    return planned;
  }
}

class MemorySavedWalk implements SavedWalk {
  WalkRoute? route;

  @override
  Future<WalkRoute?> read() async => route;

  @override
  Future<void> write(WalkRoute value) async => route = value;
}

class WalkSetup {
  WalkSetup() {
    supervisor.reports.listen((report) => failures.add(report.failure.code));
  }

  final FakeWalkService service = FakeWalkService();
  final FakePositions positions = FakePositions();
  final MemorySavedWalk store = MemorySavedWalk();
  final RecordingChannel channel = RecordingChannel();
  final StreamController<bool> online = StreamController.broadcast();
  final ErrorSupervisor supervisor = ErrorSupervisor();
  final List<String> failures = [];
  int asked = 0;

  late final WalkingRouteCubit cubit = WalkingRouteCubit(
    service: service,
    positions: positions,
    store: store,
    voice: WalkingRouteVoice(
      output: OutputCoordinator(channel),
      languageCode: () => 'en',
      now: () => DateTime(2026, 12, 24, 10, 30),
    ),
    supervisor: supervisor,
    askLocation: () async => asked++,
    online: online.stream,
    firstPosition: const Duration(seconds: 1),
  );

  Future<void> settle() async {
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<void> send(WalkPosition position) async {
    positions.events.add(position);
    await settle();
  }

  bool said(String part) => channel.spoken.any((text) => text.contains(part));

  int timesSaid(String part) =>
      channel.spoken.where((text) => text.contains(part)).length;

  /// Finds the park and starts the walk from the south end
  Future<void> startWalk() async {
    await cubit.search('Park');
    final planning = cubit.choose(cubit.state.places.first);
    await settle();
    await send(here(0));
    await planning;
    await settle();
  }
}
