import 'package:baseer/features/object_detection/domain/entities/detected_object.dart';
import 'package:baseer/features/obstacle_warning/data/obstacle_settings.dart';
import 'package:baseer/features/obstacle_warning/domain/entities/warning_level.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/pick_warning.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/rate_obstacle.dart';
import 'package:flutter_test/flutter_test.dart';

import 'obstacle_test_support.dart';

const int tableId = 60;

DetectedObject tall(
  int labelId, {
  required double top,
  required double bottom,
}) => DetectedObject(
  labelId: labelId,
  score: 0.9,
  left: 0.1,
  top: top,
  right: 0.9,
  bottom: bottom,
);

void main() {
  const pick = PickWarning(RateObstacle(ObstacleSettings.rules));
  WarningLevel? levelOf(List<DetectedObject> found) => pick(found)?.level;

  test('a small thing held close and called a table never says stop', () {
    // it floats in the middle of the photo
    expect(
      levelOf([tall(tableId, top: 0.15, bottom: 0.8)]),
      WarningLevel.caution,
    );
    // it fills the whole photo
    expect(levelOf([tall(tableId, top: 0, bottom: 1)]), WarningLevel.caution);
    // the same place is also seen as a cup
    expect(
      levelOf([
        tall(tableId, top: 0.3, bottom: 1),
        tall(cupId, top: 0.35, bottom: 1),
      ]),
      WarningLevel.caution,
    );
  });

  test('a real close table or chair still says stop', () {
    for (final labelId in ObstacleSettings.lowLabels) {
      expect(
        levelOf([tall(labelId, top: 0.3, bottom: 1)]),
        WarningLevel.danger,
        reason: '$labelId',
      );
    }
  });

  test('a cup standing on a close table does not hide the table', () {
    const cup = DetectedObject(
      labelId: cupId,
      score: 0.9,
      left: 0.4,
      top: 0.3,
      right: 0.5,
      bottom: 0.45,
    );
    expect(
      levelOf([tall(tableId, top: 0.3, bottom: 1), cup]),
      WarningLevel.danger,
    );
  });

  test('a person or a car that fills the photo still says stop', () {
    for (final labelId in [personId, carId]) {
      expect(levelOf([tall(labelId, top: 0, bottom: 1)]), WarningLevel.danger);
      expect(
        levelOf([tall(labelId, top: 0.1, bottom: 0.75)]),
        WarningLevel.danger,
      );
    }
  });
}
