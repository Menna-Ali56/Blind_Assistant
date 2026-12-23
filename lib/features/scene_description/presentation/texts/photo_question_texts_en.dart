import 'photo_question_texts.dart';

const PhotoQuestionTexts englishPhotoQuestionTexts = PhotoQuestionTexts(
  title: 'Question about the photo',
  openAction: 'Ask about the photo',
  hint:
      'Type your question about the photo or say it with the keyboard '
      'microphone.',
  fieldLabel: 'Your question',
  askAction: 'Ask',
  needsQuestion: 'Type the question first.',
  asking: 'Looking for the answer. Please wait.',
  cancel: 'Cancel',
  repeat: 'Repeat the answer',
  unsureTemplate: 'I am not sure. ${PhotoQuestionTexts.answerSlot}',
);
