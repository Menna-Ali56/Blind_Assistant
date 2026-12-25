import 'ocr_flow_texts.dart';

String _pageKept(int count) =>
    'تم حفظ الصفحة $count. صور الآن الصفحة ${count + 1}.';

String _pageTitle(int number) => 'الصفحة $number.';

const OcrFlowTexts arabicOcrFlowTexts = OcrFlowTexts(
  recognizing: 'جاري التعرف على النص. من فضلك انتظر.',
  pageKept: _pageKept,
  pageTitle: _pageTitle,
);
