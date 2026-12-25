import '../../../../core/inference/mobile_action.dart';
import '../../../../core/navigation/app_destination.dart';
import '../../detection_commands/detection_command_ids.dart';
import '../../guidance_commands/guidance_command_ids.dart';
import '../../navigation_commands/navigation_command_ids.dart';
import '../../session_commands/session_command_ids.dart';
import '../../settings_commands/settings_command_ids.dart';
import '../../settings_commands/settings_command_slots.dart';
import '../../vision_commands/vision_command_spec.dart';
import '../entities/command_locale.dart';
import 'catalog_entry.dart';

/// Maps voice intents model ids to app command catalog entries
CatalogEntry? mapVoiceIntentEntry(String intentId, Map<String, String> slots) {
  final commandId = _intentToCommand[intentId];
  if (commandId == null) return null;
  return CatalogEntry(
    id: commandId,
    locale: CommandLocale.arEg,
    slots: {...slots, ...?_fixedSlots[intentId]},
  );
}

/// Intents this app can run. A walk to a place outside opens its screen, which
/// says when no service can plan it
final Set<String> supportedVoiceIntents = _intentToCommand.keys.toSet();

final Set<String> modelCommandIds = _intentToCommand.values.toSet();

const Map<String, Map<String, String>> _fixedSlots = {
  'speech_rate_up': {
    SettingsCommandSlots.direction: SettingsCommandSlots.faster,
  },
  'speech_rate_down': {
    SettingsCommandSlots.direction: SettingsCommandSlots.slower,
  },
};

final Map<String, String> _intentToCommand = {
  'go_home': openCommandId(AppDestination.home.name),
  'open_settings': openCommandId(settingsCommandName),
  'help': SessionCommandIds.help,
  'pause': SessionCommandIds.pause,
  'resume': SessionCommandIds.resume,
  'repeat': SessionCommandIds.repeat,
  'cancel': SessionCommandIds.cancel,
  'read_text': MobileAction.openCameraOcr.code,
  'read_expiry': MobileAction.openCameraOcr.code,
  'describe_scene': MobileAction.openCameraDescribe.code,
  'navigate_to_place': GuidanceCommandIds.walk,
  'currency': MobileAction.openCameraCurrency.code,
  'what_in_front': VisionCommandIds.whatInFront,
  'obstacle_check': MobileAction.openCameraObstacle.code,
  'obstacle_start': MobileAction.openCameraObstacle.code,
  'obstacle_stop': DetectionCommandIds.stop,
  'speech_rate_up': SettingsCommandIds.voiceRateCycle,
  'speech_rate_down': SettingsCommandIds.voiceRateCycle,
};
