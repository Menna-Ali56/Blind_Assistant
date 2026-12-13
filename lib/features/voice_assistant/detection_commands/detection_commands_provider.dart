import '../../../core/output/output_module.dart';
import '../../object_detection/contracts/detection_controller.dart';
import '../domain/entities/command_outcome.dart';
import '../domain/entities/voice_command.dart';
import '../domain/repositories/command_provider.dart';
import 'detection_command_rule.dart';
import 'detection_command_rules.dart';
import 'texts/detection_command_texts.dart';
import 'texts/detection_command_texts_lookup.dart';

class DetectionCommands implements CommandProvider {
  DetectionCommands({
    required this._detection,
    this._languageCode = defaultLanguageCode,
  });

  final DetectionController Function() _detection;
  final String Function() _languageCode;

  @override
  late final List<VoiceCommand> commands = List.unmodifiable(
    detectionCommandRules.map(_commandFor),
  );

  VoiceCommand _commandFor(DetectionCommandRule rule) => VoiceCommand(
    id: rule.id,
    run: (slots) async {
      final texts = detectionCommandTextsFor(_languageCode());
      final detection = _detection();
      final status = detection.status;
      if (!rule.allowed.contains(status)) {
        return CommandOutcome(spoken: _refusal(texts, status));
      }
      rule.act(detection);
      return CommandOutcome(spoken: rule.confirm?.call(texts));
    },
  );

  String _refusal(DetectionCommandTexts texts, DetectionStatus status) =>
      status == DetectionStatus.unavailable
      ? texts.notOpen
      : texts.notAvailable;
}
