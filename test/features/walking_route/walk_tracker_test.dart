import 'package:baseer/features/walking_route/flow/walk_tracker.dart';
import 'package:flutter_test/flutter_test.dart';

import 'walk_support.dart';

void main() {
  test('a straight distance is right to the metre', () {
    expect(at(0).metersTo(at(100)), closeTo(100, 0.1));
    expect(at(0).metersTo(at(30, 40)), closeTo(50, 0.1));
  });

  test('the next step is told once before the turn and again at it', () {
    final tracker = WalkTracker(parkRoute());
    final cues = [
      for (final north in [0, 40, 75, 80, 92])
        tracker.onPosition(here(north.toDouble())),
    ];
    expect(cues, [
      WalkCue.none,
      WalkCue.none,
      WalkCue.soon,
      WalkCue.none,
      WalkCue.step,
    ]);
    expect(tracker.stepIndex, 1);
    expect(tracker.onPosition(here(100, east: 95)), WalkCue.arrived);
  });

  test('a weak position stops the turns until it is clearly better', () {
    final tracker = WalkTracker(parkRoute());
    expect(tracker.onPosition(here(90, accuracy: 60)), WalkCue.weakSignal);
    expect(tracker.stepIndex, 0);
    expect(tracker.metersLeft, isNull);
    expect(tracker.onPosition(here(90, accuracy: 60)), WalkCue.none);
    expect(tracker.onPosition(here(90, accuracy: 22)), WalkCue.none);
    expect(tracker.onPosition(here(90)), WalkCue.signalBack);
    expect(tracker.onPosition(here(90)), WalkCue.step);
  });

  test('walking away from the route stops the turns', () {
    final tracker = WalkTracker(parkRoute());
    tracker.onPosition(here(20));
    expect(tracker.onPosition(here(-10)), WalkCue.none);
    expect(tracker.onPosition(here(-45)), WalkCue.offRoute);
    expect(tracker.onPosition(here(95)), WalkCue.none);
  });

  test('a saved route used far from its start is not followed', () {
    final tracker = WalkTracker(parkRoute());
    expect(tracker.onPosition(here(-500)), WalkCue.offRoute);
  });
}
