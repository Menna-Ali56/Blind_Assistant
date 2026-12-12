import '../../../../core/constants/app_languages.dart';
import 'disclaimer_texts.dart';
import 'disclaimer_texts_ar.dart';
import 'disclaimer_texts_en.dart';

DisclaimerTexts disclaimerTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicDisclaimerTexts
    : englishDisclaimerTexts;
