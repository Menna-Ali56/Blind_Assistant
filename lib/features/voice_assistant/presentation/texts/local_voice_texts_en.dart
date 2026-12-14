import 'local_voice_texts.dart';

const LocalVoiceTexts englishLocalVoiceTexts = LocalVoiceTexts(
  askConfirmTemplate:
      'Did you mean ${LocalVoiceTexts.phraseSlot}? Say yes or no.',
  cancelled: 'Cancelled.',
  modelsMissing: 'Local voice models are not installed on this device.',
);
