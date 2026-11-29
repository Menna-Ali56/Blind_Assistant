import 'reading_texts.dart';
import 'reading_texts_ar.dart';
import 'reading_texts_en.dart';

ReadingTexts readingTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith('ar')
    ? arabicReadingTexts
    : englishReadingTexts;
