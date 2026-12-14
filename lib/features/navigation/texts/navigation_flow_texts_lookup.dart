import '../../../core/constants/app_languages.dart';
import 'navigation_flow_texts.dart';
import 'navigation_flow_texts_ar.dart';
import 'navigation_flow_texts_en.dart';

NavigationFlowTexts navigationFlowTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicNavigationFlowTexts
    : englishNavigationFlowTexts;
