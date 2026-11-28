import '../../../core/output/output_module.dart';
import '../../ocr/contracts/reading_controller.dart';
import '../../ocr/contracts/reading_status.dart';
import '../domain/entities/command_outcome.dart';
import '../domain/entities/voice_command.dart';
import '../domain/repositories/command_provider.dart';
import 'ocr_command_rule.dart';
import 'ocr_command_rules.dart';
import 'texts/ocr_command_texts.dart';
import 'texts/ocr_command_texts_lookup.dart';

class OcrCommands implements CommandProvider {
  OcrCommands({
    required this._reading,
    required this._cancelFlow,
    this._languageCode = defaultLanguageCode,
  });

  final ReadingController Function() _reading;
  final void Function() _cancelFlow;
  final String Function() _languageCode;

  @override
  late final List<VoiceCommand> commands = List.unmodifiable(
    ocrCommandRules(cancelFlow: _cancelFlow).map(_commandFor),
  );

  VoiceCommand _commandFor(OcrCommandRule rule) => VoiceCommand(
    id: rule.id,
    run: (slots) async {
      final texts = ocrCommandTextsFor(_languageCode());
      final reading = _reading();
      if (!rule.allowed.contains(reading.status)) {
        return CommandOutcome(spoken: _refusal(texts, reading.status));
      }
      await rule.act(reading);
      return CommandOutcome(spoken: rule.confirm?.call(texts));
    },
  );

  String _refusal(OcrCommandTexts texts, ReadingStatus status) =>
      status == ReadingStatus.empty ? texts.nothingToRead : texts.notAvailable;
}
