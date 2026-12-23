import 'package:baseer/features/obstacle_warning/data/obstacle_settings.dart';
import 'package:baseer/features/obstacle_warning/data/warning_log.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/pick_warning.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/rate_obstacle.dart';
import 'package:baseer/features/obstacle_warning/presentation/texts/obstacle_texts_en.dart';
import 'package:flutter_test/flutter_test.dart';

import 'obstacle_test_support.dart';

void main() {
  test('each warning is written with its name, score and box size', () {
    const pick = PickWarning(RateObstacle(ObstacleSettings.rules));
    final lines = <String>[];
    WarningLog(
      nameOf: englishObstacleTexts.labelOf,
      write: lines.add,
    ).add(pick([box(score: 0.87, height: 0.6)])!);
    expect(lines, [
      'baseer_warning name=person level=danger score=0.87 width=0.20 '
          'height=0.60 left=0.40 top=0.00',
    ]);
  });
}
