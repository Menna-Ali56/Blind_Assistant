import '../../object_detection/contracts/detection_controller.dart';
import 'detection_command_ids.dart';
import 'detection_command_rule.dart';

/// Each command and the detection states where it makes sense
final List<DetectionCommandRule> detectionCommandRules = [
  DetectionCommandRule(
    id: DetectionCommandIds.start,
    allowed: const {DetectionStatus.stopped},
    act: (detection) => detection.restart(),
  ),
  DetectionCommandRule(
    id: DetectionCommandIds.pause,
    allowed: const {DetectionStatus.running},
    act: (detection) => detection.pause(),
    confirm: (texts) => texts.paused,
  ),
  DetectionCommandRule(
    id: DetectionCommandIds.resume,
    allowed: const {DetectionStatus.paused},
    act: (detection) => detection.resume(),
    confirm: (texts) => texts.resumed,
  ),
  DetectionCommandRule(
    id: DetectionCommandIds.repeat,
    allowed: const {DetectionStatus.running, DetectionStatus.paused},
    act: (detection) => detection.repeat(),
  ),
  DetectionCommandRule(
    id: DetectionCommandIds.stop,
    allowed: const {
      DetectionStatus.starting,
      DetectionStatus.running,
      DetectionStatus.paused,
    },
    act: (detection) => detection.stop(),
  ),
];
