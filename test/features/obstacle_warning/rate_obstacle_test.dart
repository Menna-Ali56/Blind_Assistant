import 'package:baseer/features/object_detection/domain/entities/object_mention.dart';
import 'package:baseer/features/obstacle_warning/data/obstacle_settings.dart';
import 'package:baseer/features/obstacle_warning/domain/entities/warning_level.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/pick_warning.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/rate_obstacle.dart';
import 'package:flutter_test/flutter_test.dart';

import 'obstacle_test_support.dart';

void main() {
  const rules = ObstacleSettings.rules;
  const rate = RateObstacle(rules);
  const pick = PickWarning(rate);

  test('levels grow with box size in the walking path', () {
    expect(rate(box(height: rules.infoSize))?.level, WarningLevel.info);
    expect(rate(box(height: rules.cautionSize))?.level, WarningLevel.caution);
    expect(rate(box(height: rules.dangerSize))?.level, WarningLevel.danger);
    expect(rate(box(height: rules.dangerSize))?.side, ObjectSide.ahead);
  });

  test('small boxes give no warning', () {
    expect(rate(box(height: rules.infoSize / 2)), isNull);
  });

  test('objects outside the path are capped at the side level', () {
    final left = rate(box(centerX: 0.05, width: 0.1, height: 0.9));
    final right = rate(box(centerX: 0.95, width: 0.1, height: 0.9));
    expect(left?.level, rules.sideLevel);
    expect(left?.side, ObjectSide.left);
    expect(right?.side, ObjectSide.right);
  });

  test('labels outside the obstacle list and weak scores are ignored', () {
    expect(rate(box(labelId: cupId, height: 0.9)), isNull);
    expect(rate(box(score: rules.minScore / 2, height: 0.9)), isNull);
  });

  test('pick keeps the most urgent then the biggest box', () {
    final best = pick([
      box(labelId: carId, height: rules.cautionSize),
      box(height: rules.dangerSize),
      box(labelId: carId, height: rules.infoSize),
    ]);
    expect(best?.labelId, personId);
    expect(best?.level, WarningLevel.danger);

    final tie = pick([
      box(height: rules.cautionSize),
      box(labelId: carId, height: rules.cautionSize + 0.05),
    ]);
    expect(tie?.labelId, carId);
  });

  test('pick gives nothing for an empty frame', () {
    expect(pick(const []), isNull);
  });
}
