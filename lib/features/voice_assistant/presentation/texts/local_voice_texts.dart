class LocalVoiceTexts {
  const LocalVoiceTexts({
    required this.askConfirmTemplate,
    required this.cancelled,
    required this.modelsMissing,
    required this.unavailable,
    required this.notACommand,
  });

  static const String phraseSlot = '{phrase}';

  final String askConfirmTemplate;
  final String cancelled;
  final String modelsMissing;
  final String unavailable;
  final String notACommand;

  String askConfirm(String phrase) =>
      askConfirmTemplate.replaceAll(phraseSlot, phrase);
}
