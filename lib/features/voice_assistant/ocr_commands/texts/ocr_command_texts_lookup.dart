import '../../../../core/constants/app_languages.dart';
import 'ocr_command_texts.dart';
import 'ocr_command_texts_ar.dart';
import 'ocr_command_texts_en.dart';

OcrCommandTexts ocrCommandTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicOcrCommandTexts
    : englishOcrCommandTexts;
