import 'ocr_flow_texts.dart';

String _pageKept(int count) =>
    'Page $count is saved. Now photograph page ${count + 1}.';

String _pageTitle(int number) => 'Page $number.';

const OcrFlowTexts englishOcrFlowTexts = OcrFlowTexts(
  recognizing: 'Recognizing the text. Please wait.',
  pageKept: _pageKept,
  pageTitle: _pageTitle,
);
