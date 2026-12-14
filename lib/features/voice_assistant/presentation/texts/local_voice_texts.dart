class LocalVoiceTexts {
  const LocalVoiceTexts({
    required this.askConfirmTemplate,
    required this.cancelled,
    required this.modelsMissing,
  });

  static const String phraseSlot = '{phrase}';

  final String askConfirmTemplate;
  final String cancelled;
  final String modelsMissing;

  String askConfirm(String phrase) =>
      askConfirmTemplate.replaceAll(phraseSlot, phrase);
}
