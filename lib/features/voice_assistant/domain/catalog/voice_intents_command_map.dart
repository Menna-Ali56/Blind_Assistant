import '../../../../core/inference/mobile_action.dart';
import '../../../../core/navigation/app_destination.dart';
import '../../detection_commands/detection_command_ids.dart';
import '../../navigation_commands/navigation_command_ids.dart';
import '../../ocr_commands/ocr_command_ids.dart';
import '../../settings_commands/settings_command_ids.dart';
import '../../vision_commands/vision_command_spec.dart';
import '../entities/command_locale.dart';
import 'catalog_entry.dart';

/// Maps voice intents model ids to app command catalog entries
CatalogEntry? mapVoiceIntentEntry(String intentId, Map<String, String> slots) {
  final commandId = _intentToCommand[intentId];
  if (commandId == null) return null;
  return CatalogEntry(id: commandId, locale: CommandLocale.arEg, slots: slots);
}

final Map<String, String> _intentToCommand = {
  'go_home': openCommandId(AppDestination.home.name),
  'open_settings': openCommandId(settingsCommandName),
  'pause': OcrCommandIds.pause,
  'resume': OcrCommandIds.resume,
  'repeat': OcrCommandIds.repeat,
  'cancel': OcrCommandIds.cancel,
  'read_text': MobileAction.openCameraOcr.code,
  'read_expiry': MobileAction.openCameraOcr.code,
  'describe_scene': MobileAction.openCameraDescribe.code,
  'currency': MobileAction.openCameraCurrency.code,
  'what_in_front': VisionCommandIds.whatInFront,
  'obstacle_check': MobileAction.openCameraObstacle.code,
  'obstacle_start': DetectionCommandIds.start,
  'obstacle_stop': DetectionCommandIds.stop,
  'navigate_to_place': MobileAction.openCameraQr.code,
  'speech_rate_up': SettingsCommandIds.voiceRateCycle,
  'speech_rate_down': SettingsCommandIds.voiceRateCycle,
};
