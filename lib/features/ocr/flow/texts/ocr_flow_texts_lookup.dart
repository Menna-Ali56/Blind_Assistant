import 'ocr_flow_texts.dart';
import 'ocr_flow_texts_ar.dart';
import 'ocr_flow_texts_en.dart';

OcrFlowTexts ocrFlowTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith('ar')
    ? arabicOcrFlowTexts
    : englishOcrFlowTexts;
