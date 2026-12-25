import '../../../../core/constants/app_languages.dart';
import 'reading_texts.dart';
import 'reading_texts_ar.dart';
import 'reading_texts_en.dart';

ReadingTexts readingTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicReadingTexts
    : englishReadingTexts;
