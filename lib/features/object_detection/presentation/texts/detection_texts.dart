import '../../domain/entities/object_mention.dart';
import '../cubit/detection_stage.dart';

class DetectionTexts {
  const DetectionTexts({
    required this.title,
    required this.previewLabel,
    required this.stopAction,
    required this.pauseAction,
    required this.resumeAction,
    required this.pausedMessage,
    required this.startAction,
    required this.hubHint,
    required this.hubAction,
    required this.nothingSeen,
    required this.tooDark,
    required this.sureTemplate,
    required this.maybeTemplate,
    required this.joiner,
    required this.sides,
    required this.labels,
    required this.messages,
  });

  static const String objectSlot = '{object}';
  static const String sideSlot = '{side}';

  final String title;
  final String previewLabel;
  final String stopAction;
  final String pauseAction;
  final String resumeAction;
  final String pausedMessage;
  final String startAction;
  final String hubHint;
  final String hubAction;
  final String nothingSeen;
  final String tooDark;
  final String sureTemplate;
  final String maybeTemplate;
  final String joiner;
  final Map<ObjectSide, String> sides;
  final List<String> labels;
  final Map<DetectionStage, String> messages;

  String spoken(DetectionStage stage) => messages[stage] ?? '';

  /// In the dark an empty list does not mean that nothing is there
  String sentence(List<ObjectMention> mentions, {bool isDark = false}) {
    if (mentions.isEmpty) return isDark ? tooDark : nothingSeen;
    return mentions.map(mention).join(joiner);
  }

  String mention(ObjectMention item) =>
      (item.sure ? sureTemplate : maybeTemplate)
          .replaceAll(objectSlot, labelOf(item.labelId))
          .replaceAll(sideSlot, sides[item.side] ?? '');

  String labelOf(int id) => id >= 0 && id < labels.length ? labels[id] : '';
}
