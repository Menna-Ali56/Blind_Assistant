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

  String sentence(ObstacleWarning warning) =>
      _fill(warning.level, warning.labelId, warning.side);

  String _fill(WarningLevel level, int labelId, ObjectSide side) =>
      (templates[level] ?? '')
          .replaceAll(objectSlot, labelOf(labelId))
          .replaceAll(sideSlot, sides[side] ?? '');

  /// Every sentence [level] can say about [labelIds] on [side]
  List<String> sentences(
    WarningLevel level,
    Iterable<int> labelIds,
    ObjectSide side,
  ) => [for (final id in labelIds) _fill(level, id, side)];

  String labelOf(int id) => id >= 0 && id < labels.length ? labels[id] : '';
}
