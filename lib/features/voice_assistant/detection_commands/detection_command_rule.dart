import '../../object_detection/contracts/detection_controller.dart';
import 'texts/detection_command_texts.dart';

typedef DetectionAction = void Function(DetectionController detection);

class DetectionCommandRule {
  const DetectionCommandRule({
    required this.id,
    required this.allowed,
    required this.act,
    this.confirm,
  });

  final String id;
  final Set<DetectionStatus> allowed;
  final DetectionAction act;

  /// Only when the screen does not already say something for the change
  final String Function(DetectionCommandTexts texts)? confirm;
}
