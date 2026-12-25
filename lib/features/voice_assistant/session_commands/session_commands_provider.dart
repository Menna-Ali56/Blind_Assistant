import '../../navigation/contracts/navigation_controller.dart';
import '../../object_detection/contracts/detection_controller.dart';
import '../domain/entities/command_outcome.dart';
import '../domain/entities/voice_command.dart';
import '../domain/repositories/command_provider.dart';
import 'session_command_ids.dart';
import 'session_targets.dart';
import 'texts/session_command_texts_lookup.dart';

/// Sends a short word to the screen that is working or reads the help
class SessionCommands implements CommandProvider {
  SessionCommands({
    required this._find,
    required this._detection,
    required this._navigation,
    required this._languageCode,
  });

  final VoiceCommand? Function(String id) _find;
  final DetectionController Function() _detection;
  final NavigationController Function() _navigation;
  final String Function() _languageCode;

  @override
  late final List<VoiceCommand> commands = [
    for (final id in SessionCommandIds.all)
      VoiceCommand(id: id, run: (slots) => _run(id, slots)),
  ];

  Future<CommandOutcome> _run(String id, Map<String, String> slots) async {
    final texts = sessionCommandTextsFor(_languageCode());
    if (id == SessionCommandIds.help) return CommandOutcome(spoken: texts.help);
    final target = sessionTarget(
      id,
      detection: _detection().status,
      navigation: _navigation().status,
    );
    final command = target == null ? null : _find(target);
    if (command == null) return CommandOutcome(spoken: texts.nothingRunning);
    return command.run(slots);
  }
}
