import '../../../object_detection/domain/entities/object_mention.dart';
import '../../domain/entities/obstacle_warning.dart';
import '../../domain/entities/warning_level.dart';

class ObstacleTexts {
  const ObstacleTexts({
    required this.templates,
    required this.sides,
    required this.labels,
  });

  static const String objectSlot = '{object}';
  static const String sideSlot = '{side}';

  final Map<WarningLevel, String> templates;
  final Map<ObjectSide, String> sides;
  final List<String> labels;

  String sentence(ObstacleWarning warning) => (templates[warning.level] ?? '')
      .replaceAll(objectSlot, labelOf(warning.labelId))
      .replaceAll(sideSlot, sides[warning.side] ?? '');

  /// Every sentence [level] can say about [labelIds] on [side]
  List<String> sentences(
    WarningLevel level,
    Iterable<int> labelIds,
    ObjectSide side,
  ) => [
    for (final id in labelIds)
      sentence(ObstacleWarning(labelId: id, side: side, level: level, size: 0)),
  ];

  String labelOf(int id) => id >= 0 && id < labels.length ? labels[id] : '';
}
