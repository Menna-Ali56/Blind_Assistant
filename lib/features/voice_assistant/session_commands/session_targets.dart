import '../../navigation/contracts/navigation_controller.dart';
import '../../object_detection/contracts/detection_controller.dart';
import '../detection_commands/detection_command_ids.dart';
import '../guidance_commands/guidance_command_ids.dart';
import '../ocr_commands/ocr_command_ids.dart';
import 'session_command_ids.dart';

const Map<String, String> _reading = {
  SessionCommandIds.pause: OcrCommandIds.pause,
  SessionCommandIds.resume: OcrCommandIds.resume,
  SessionCommandIds.repeat: OcrCommandIds.repeat,
  SessionCommandIds.cancel: OcrCommandIds.cancel,
};

const Map<String, String> _detecting = {
  SessionCommandIds.pause: DetectionCommandIds.pause,
  SessionCommandIds.resume: DetectionCommandIds.resume,
  SessionCommandIds.repeat: DetectionCommandIds.repeat,
  SessionCommandIds.cancel: DetectionCommandIds.stop,
};

const Map<String, String> _guiding = {
  SessionCommandIds.repeat: GuidanceCommandIds.repeat,
  SessionCommandIds.cancel: GuidanceCommandIds.cancel,
};

const Set<DetectionStatus> _detectionIdle = {
  DetectionStatus.unavailable,
  DetectionStatus.stopped,
};

const Set<NavigationStatus> _navigationIdle = {
  NavigationStatus.unavailable,
  NavigationStatus.idle,
  NavigationStatus.arrived,
};

/// Finds the exact command for a short word from what is running now
String? sessionTarget(
  String id, {
  required DetectionStatus detection,
  required NavigationStatus navigation,
}) {
  if (!_detectionIdle.contains(detection)) return _detecting[id];
  if (!_navigationIdle.contains(navigation) && _guiding.containsKey(id)) {
    return _guiding[id];
  }
  return _reading[id];
}
