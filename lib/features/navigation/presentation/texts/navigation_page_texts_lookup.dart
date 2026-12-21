import '../../../../core/constants/app_languages.dart';
import 'navigation_page_texts.dart';
import 'navigation_page_texts_ar.dart';
import 'navigation_page_texts_en.dart';

NavigationPageTexts navigationPageTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicNavigationPageTexts
    : englishNavigationPageTexts;
