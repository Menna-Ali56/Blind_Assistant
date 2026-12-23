class CurrencyFlowTexts {
  const CurrencyFlowTexts({
    required this.recognizing,
    required this.notSure,
    required this.gaveUp,
    required this.title,
    required this.scanAgain,
    required this.close,
    required this.egyptianAmount,
  });

  final String recognizing;
  final String notSure;
  final String gaveUp;
  final String title;
  final String scanAgain;
  final String close;
  final String Function(int amount) egyptianAmount;
}
