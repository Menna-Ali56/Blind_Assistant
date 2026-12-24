import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/features/object_detection/domain/entities/detected_object.dart';
import 'package:baseer/features/obstacle_warning/data/obstacle_settings.dart';
import 'package:baseer/features/obstacle_warning/domain/entities/warning_level.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/pick_warning.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/rate_obstacle.dart';
import 'package:baseer/features/obstacle_warning/presentation/obstacle_voice.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/output/output_test_support.dart';
import 'obstacle_test_support.dart';

class _Preparer implements SpeechPreparer {
  final List<String> texts = [];

  @override
  Future<void> prepare(
    List<String> texts, {
    required String languageCode,
  }) async => this.texts.addAll(texts);
}

const int _labels = 80;
const List<double> _places = [0.1, 0.25, 0.3, 0.5, 0.7, 0.75, 0.9];
const List<double> _heights = [0.3, 0.4, 0.6, 0.9, 1];

void main() {
  test('no danger or caution can come up without prepared words', () async {
    final ready = _Preparer();
    final voice = ObstacleVoice(
      output: OutputCoordinator(RecordingOutputChannel()),
      languageCode: () => AppLanguages.arabic,
      preparer: ready,
    );
    await voice.prepare();
    const pick = PickWarning(RateObstacle(ObstacleSettings.rules));
    final told = <String>{};
    for (var label = 0; label < _labels; label++) {
      for (final place in _places) {
        for (final height in _heights) {
          final high = box(labelId: label, centerX: place, height: height);
          // the same thing standing on the floor
          final low = DetectedObject(
            labelId: label,
            score: high.score,
            left: high.left,
            top: 1 - height,
            right: high.right,
            bottom: 1,
          );
          for (final warning in [
            ...pick.all([high]),
            ...pick.all([low]),
          ]) {
            if (warning.level.isAbove(WarningLevel.info)) {
              told.add(voice.texts.sentence(warning));
            }
          }
        }
      }
    }
    expect(told.where((text) => text.startsWith('قف')), hasLength(15));
    expect(told.difference(ready.texts.toSet()), isEmpty);
  });
}
