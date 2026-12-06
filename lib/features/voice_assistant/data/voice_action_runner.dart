import '../../../core/inference/inference_results.dart';
import '../domain/entities/command_outcome.dart';
import '../domain/repositories/command_registry.dart';
import '../presentation/texts/voice_assistant_texts_lookup.dart';

class VoiceActionRunner {
  const VoiceActionRunner({
    required CommandRegistry registry,
    required String Function() languageCode,
  }) : this._init(registry, languageCode);

  const VoiceActionRunner._init(this._registry, this._languageCode);

  final CommandRegistry _registry;
  final String Function() _languageCode;

  Future<CommandOutcome> run(VoiceCommandResult result) async {
    final action = result.action;
    if (action == null) return CommandOutcome(spoken: result.spokenResponse);
    final command = _registry.find(action.code);
    if (command == null) {
      final texts = voiceAssistantTextsFor(_languageCode());
      return CommandOutcome(spoken: texts.featureNotReady);
    }
    final outcome = await command.run(const {});
    return CommandOutcome(spoken: outcome.spoken ?? result.spokenResponse);
  }
}
