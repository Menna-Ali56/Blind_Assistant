import 'currency_flow_texts.dart';

String _egyptianAmount(int amount) =>
    amount == 1 ? '1 Egyptian pound' : '$amount Egyptian pounds';

const CurrencyFlowTexts englishCurrencyFlowTexts = CurrencyFlowTexts(
  recognizing: 'Recognizing the currency. Please wait.',
  notSure:
      'I am not sure about the amount. Hold the note steady and try again.',
  title: 'Currency recognition',
  scanAgain: 'Scan another note',
  close: 'Close',
  egyptianAmount: _egyptianAmount,
);
