class CurrencyFlowTexts {
  const CurrencyFlowTexts({
    required this.recognizing,
    required this.notSure,
    required this.gaveUp,
    required this.title,
    required this.scanAgain,
    required this.close,
    required this.egyptianAmount,
    required this.estimateNote,
  });

  final String recognizing;
  final String notSure;
  final String gaveUp;
  final String title;
  final String scanAgain;
  final String close;
  final String Function(int amount) egyptianAmount;

  /// The app never tells a real note from a fake one
  final String estimateNote;
}
