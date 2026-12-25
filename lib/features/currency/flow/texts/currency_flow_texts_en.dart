import 'currency_flow_texts.dart';

String _egyptianAmount(int amount) =>
    amount == 1 ? '1 Egyptian pound' : '$amount Egyptian pounds';

const CurrencyFlowTexts englishCurrencyFlowTexts = CurrencyFlowTexts(
  recognizing: 'Recognizing the currency. Please wait.',
  notSure:
      'I am not sure about the amount. Flatten the note, show all of it and try again.',
  gaveUp:
      'I could not tell the amount. Try in better light or ask someone for help.',
  title: 'Currency recognition',
  scanAgain: 'Scan another note',
  close: 'Close',
  egyptianAmount: _egyptianAmount,
  estimateNote:
      'This is an estimate from the photo and it can not find fake money.',
);
