import '../../../../core/inference/photo_answer.dart';

class PhotoQuestionTexts {
  const PhotoQuestionTexts({
    required this.title,
    required this.openAction,
    required this.hint,
    required this.fieldLabel,
    required this.askAction,
    required this.needsQuestion,
    required this.asking,
    required this.cancel,
    required this.repeat,
    required this.unsureTemplate,
  });

  static const String answerSlot = '{answer}';

  final String title;
  final String openAction;
  final String hint;
  final String fieldLabel;
  final String askAction;
  final String needsQuestion;
  final String asking;
  final String cancel;
  final String repeat;
  final String unsureTemplate;

  /// An answer the model is not sure about always says so
  String spoken(PhotoAnswer answer) => answer.isSure
      ? answer.answer
      : unsureTemplate.replaceAll(answerSlot, answer.answer);
}
