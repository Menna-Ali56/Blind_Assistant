import '../../../../core/constants/app_languages.dart';
import 'home_texts.dart';
import 'home_texts_ar.dart';
import 'home_texts_en.dart';

HomeTexts homeTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicHomeTexts
    : englishHomeTexts;
