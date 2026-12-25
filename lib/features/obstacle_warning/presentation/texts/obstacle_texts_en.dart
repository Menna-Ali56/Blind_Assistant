import '../../../object_detection/domain/entities/object_mention.dart';
import '../../../object_detection/presentation/texts/object_labels_en.dart';
import '../../domain/entities/warning_level.dart';
import 'obstacle_texts.dart';

String _near(String label) => 'close';

const ObstacleTexts englishObstacleTexts = ObstacleTexts(
  templates: {
    WarningLevel.info: '${ObstacleTexts.objectSlot} ${ObstacleTexts.sideSlot}',
    WarningLevel.caution:
        'Careful, ${ObstacleTexts.objectSlot} ${ObstacleTexts.sideSlot}',
    WarningLevel.danger:
        'Stop, ${ObstacleTexts.objectSlot} ${ObstacleTexts.nearSlot} ${ObstacleTexts.sideSlot}',
  },
  sides: {
    ObjectSide.left: 'on your left',
    ObjectSide.ahead: 'ahead',
    ObjectSide.right: 'on your right',
  },
  labels: englishObjectLabels,
  nearWord: _near,
);
