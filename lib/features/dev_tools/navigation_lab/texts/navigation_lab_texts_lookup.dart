import '../../../../core/constants/app_languages.dart';
import 'navigation_lab_texts.dart';
import 'navigation_lab_texts_ar.dart';
import 'navigation_lab_texts_en.dart';

NavigationLabTexts navigationLabTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicNavigationLabTexts
    : englishNavigationLabTexts;
