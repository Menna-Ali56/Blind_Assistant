import '../../../../core/spoken_text/arabic_marks.dart';
import '../../../object_detection/domain/entities/object_mention.dart';
import '../../../object_detection/presentation/texts/object_labels_ar.dart';
import '../../domain/entities/warning_level.dart';
import 'obstacle_texts.dart';

/// A thing whose first word ends in a closed ta is feminine
String _near(String label) {
  final first = label.split(' ').first;
  if (first.endsWith(ArabicMarks.closedTa)) return 'قريبة';
  return 'قريب';
}

const ObstacleTexts arabicObstacleTexts = ObstacleTexts(
  templates: {
    WarningLevel.info: '${ObstacleTexts.objectSlot} ${ObstacleTexts.sideSlot}',
    WarningLevel.caution:
        'انتبه، ${ObstacleTexts.objectSlot} ${ObstacleTexts.sideSlot}',
    WarningLevel.danger:
        'قف، ${ObstacleTexts.objectSlot} ${ObstacleTexts.nearSlot} ${ObstacleTexts.sideSlot}',
  },
  sides: {
    ObjectSide.left: 'على اليسار',
    ObjectSide.ahead: 'أمامك',
    ObjectSide.right: 'على اليمين',
  },
  labels: arabicObjectLabels,
  nearWord: _near,
);
