import 'package:baseer/features/object_detection/domain/entities/detected_object.dart';
import 'package:baseer/features/obstacle_warning/data/obstacle_settings.dart';
import 'package:baseer/features/obstacle_warning/domain/entities/obstacle_warning.dart';
import 'package:baseer/features/obstacle_warning/domain/entities/warning_level.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/pick_warning.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/rate_obstacle.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/warning_filter.dart';
import 'package:flutter_test/flutter_test.dart';

import 'obstacle_test_support.dart';

const int tableId = 60;

/// A table that stands on the floor with its box up to the photo edge
DetectedObject table({double height = 0.6, double centerX = 0.5}) =>
    DetectedObject(
      labelId: tableId,
      score: 0.6,
      left: centerX - 0.3,
      top: 1 - height,
      right: centerX + 0.3,
      bottom: 1,
    );

void main() {
  const rules = ObstacleSettings.repeat;
  const pick = PickWarning(RateObstacle(ObstacleSettings.rules));
  const frame = Duration(milliseconds: 600);
  late FakeClock clock;
  late WarningFilter filter;

  setUp(() {
    clock = FakeClock();
    filter = WarningFilter(rules, now: clock.call);
  });

  ObstacleWarning? see(List<DetectedObject> found, {bool hears = true}) {
    clock.advance(frame);
    final warning = filter.pass(pick.all(found));
    if (warning != null && hears) filter.heard(warning);
    return warning;
  }

  int count(Iterable<List<DetectedObject>> frames) =>
      frames.where((found) => see(found) != null).length;

  test('a table that stays is told once and not 17 times', () {
    // ten minutes of results, the box shakes and sometimes gets lost
    const shake = [0.6, 0.63, 0.57, 0.5, 0.61, 0.58];
    final frames = [
      for (var i = 0; i < 1000; i++)
        i % 9 == 8 || i % 60 > 50
            ? const <DetectedObject>[]
            : [table(height: shake[i % shake.length])],
    ];
    expect(count(frames), 1);
  });

  test('the same table is told again at once each time it comes closer', () {
    expect(see([table()])?.level, WarningLevel.danger);
    expect(see([table(height: 0.65)]), isNull);
    expect(see([table(height: 0.71)]), isNotNull);
    expect(see([table(height: 0.72)]), isNull);
    expect(see([table(height: 0.83)]), isNotNull);
  });

  test('a higher level goes out at once', () {
    see([box(height: 0.5)]);
    expect(see([box(height: 0.5)])?.level, WarningLevel.caution);
    expect(see([box(height: 0.56)])?.level, WarningLevel.danger);
  });

  test('a new thing is told while the old one is still there', () {
    see([table()]);
    final person = box(height: 0.6);
    expect(see([table(), person])?.labelId, personId);
    expect(see([table(), person]), isNull);
    // a second table in another place is a new thing too
    see([table(centerX: 0.2)]);
    clock.advance(rules.stepTime);
    expect(see([table(centerX: 0.65), table(centerX: 0.2)]), isNotNull);
  });

  test('a person who walks across is one person', () {
    final frames = [
      for (var x = 0.35; x < 0.7; x += 0.1) [box(centerX: x, height: 0.6)],
    ];
    expect(count(frames), 1);
  });

  test('a thing that went away and came back closer is told again', () {
    see([table(height: 0.8)]);
    for (var i = 0; i < rules.fartherFrames; i++) {
      expect(see([table(height: 0.56)]), isNull);
    }
    expect(see([table(height: 0.7)]), isNotNull);
  });

  test('a thing not seen for long is new again', () {
    see([table()]);
    clock.advance(rules.forgetAfter);
    expect(see([table()]), isNotNull);
  });

  test('a warning cut before its end is told again and not lost', () {
    expect(see([table()], hears: false), isNotNull);
    final person = box(height: 0.6);
    expect(see([table(), person])?.labelId, personId);
    expect(see([table(), person])?.labelId, tableId);
    expect(see([table(), person]), isNull);
  });

  test('two warnings never cut each other in turns', () {
    final both = [table(), box(height: 0.6)];
    expect(see(both, hears: false), isNotNull);
    expect(see(both, hears: false), isNotNull);
    expect(see(both, hears: false), isNull);
    clock.advance(rules.retryAfter);
    expect(see(both), isNotNull);
  });

  test('a caution needs two results in a row and a danger only one', () {
    final far = box(height: 0.4);
    expect(see([far]), isNull);
    expect(see(const []), isNull);
    expect(see([far]), isNull);
    expect(see([far])?.level, WarningLevel.caution);
  });

  test('reset forgets everything', () {
    see([table()]);
    filter.reset();
    expect(see([table()]), isNotNull);
  });
}
