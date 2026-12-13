import '../../../object_detection/domain/entities/object_mention.dart';
import '../../../object_detection/presentation/texts/object_labels_ar.dart';
import '../../domain/entities/warning_level.dart';
import 'obstacle_texts.dart';

const ObstacleTexts arabicObstacleTexts = ObstacleTexts(
  templates: {
    WarningLevel.info: '${ObstacleTexts.objectSlot} ${ObstacleTexts.sideSlot}',
    WarningLevel.caution:
        'انتبه، ${ObstacleTexts.objectSlot} ${ObstacleTexts.sideSlot}',
    WarningLevel.danger:
        'قف، ${ObstacleTexts.objectSlot} قريب ${ObstacleTexts.sideSlot}',
  },
  sides: {
    ObjectSide.left: 'على الشمال',
    ObjectSide.ahead: 'قدامك',
    ObjectSide.right: 'على اليمين',
  },
  labels: arabicObjectLabels,
);
