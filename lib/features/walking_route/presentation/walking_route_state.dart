import 'package:equatable/equatable.dart';

import '../../../core/errors/failures/failure.dart';
import '../domain/walk_place.dart';
import '../domain/walk_route.dart';
import '../flow/walk_tracker.dart';

enum WalkStage {
  notReady,
  asking,
  searching,
  choosing,
  planning,
  guiding,
  arrived,
  failed,
}

class WalkingRouteState extends Equatable {
  const WalkingRouteState({
    this.stage = WalkStage.asking,
    this.places = const [],
    this.route,
    this.stepIndex = 0,
    this.metersLeft,
    this.trouble = WalkTrouble.none,
    this.failure,
    this.saved,
  });

  const WalkingRouteState.stopped(
    Failure failure,
    WalkStage stage, [
    WalkRoute? saved,
  ]) : this(stage: stage, failure: failure, saved: saved);

  final WalkStage stage;
  final List<WalkPlace> places;
  final WalkRoute? route;
  final int stepIndex;
  final int? metersLeft;
  final WalkTrouble trouble;
  final Failure? failure;

  /// An older route that can be used while there is no internet
  final WalkRoute? saved;

  @override
  List<Object?> get props => [
    stage,
    places,
    route,
    stepIndex,
    metersLeft,
    trouble,
    failure,
    saved,
  ];
}
