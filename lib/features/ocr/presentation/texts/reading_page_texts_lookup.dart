import '../../../../core/constants/app_languages.dart';
import 'reading_page_texts.dart';
import 'reading_page_texts_ar.dart';
import 'reading_page_texts_en.dart';

ReadingPageTexts readingPageTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicReadingPageTexts
    : englishReadingPageTexts;
