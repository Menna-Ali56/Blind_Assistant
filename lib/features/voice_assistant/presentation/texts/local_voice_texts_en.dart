import 'local_voice_texts.dart';

const LocalVoiceTexts englishLocalVoiceTexts = LocalVoiceTexts(
  askConfirmTemplate:
      'Did you mean ${LocalVoiceTexts.phraseSlot}? Say yes or no.',
  cancelled: 'Cancelled.',
  modelsMissing: 'Local voice models are not installed on this device.',
  unavailable: 'This feature is not available yet.',
  notACommand: 'I did not hear a command. Say help to hear the commands.',
);
