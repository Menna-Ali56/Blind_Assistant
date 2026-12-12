import 'package:baseer/features/object_detection/domain/entities/object_mention.dart';
import 'package:baseer/features/obstacle_warning/domain/entities/obstacle_warning.dart';
import 'package:baseer/features/obstacle_warning/domain/entities/warning_level.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/warning_filter.dart';
import 'package:flutter_test/flutter_test.dart';

import 'obstacle_test_support.dart';

void main() {
  const repeatAfter = Duration(seconds: 4);
  const clearFrames = 3;
  late FakeClock clock;
  late WarningFilter filter;

  ObstacleWarning warning(WarningLevel level, {int labelId = personId}) =>
      ObstacleWarning(
        labelId: labelId,
        side: ObjectSide.ahead,
        level: level,
        size: 0.4,
      );

  setUp(() {
    clock = FakeClock();
    filter = WarningFilter(
      confirmFrames: 2,
      dangerConfirmFrames: 1,
      repeatAfter: repeatAfter,
      clearFrames: clearFrames,
      now: clock.call,
    );
  });

  test('a caution needs two frames in a row', () {
    expect(filter.pass(warning(WarningLevel.caution)), isNull);
    expect(filter.pass(warning(WarningLevel.caution)), isNotNull);
  });

  test('a danger goes out from the first frame', () {
    expect(filter.pass(warning(WarningLevel.danger)), isNotNull);
  });

  test('the same warning is not repeated inside the window', () {
    filter.pass(warning(WarningLevel.danger));
    expect(filter.pass(warning(WarningLevel.danger)), isNull);
    clock.advance(repeatAfter);
    expect(filter.pass(warning(WarningLevel.danger)), isNotNull);
  });

  test('a higher level breaks the window at once', () {
    filter.pass(warning(WarningLevel.caution));
    filter.pass(warning(WarningLevel.caution));
    expect(filter.pass(warning(WarningLevel.danger)), isNotNull);
  });

  test('a lower level stays quiet inside the window', () {
    filter.pass(warning(WarningLevel.danger));
    filter.pass(warning(WarningLevel.caution, labelId: carId));
    expect(filter.pass(warning(WarningLevel.caution, labelId: carId)), isNull);
  });

  test('an empty stretch clears memory so the object is said again', () {
    filter.pass(warning(WarningLevel.danger));
    for (var i = 0; i < clearFrames; i++) {
      filter.pass(null);
    }
    expect(filter.pass(warning(WarningLevel.danger)), isNotNull);
  });

  test('reset forgets everything', () {
    filter.pass(warning(WarningLevel.danger));
    filter.reset();
    expect(filter.pass(warning(WarningLevel.danger)), isNotNull);
  });
}
