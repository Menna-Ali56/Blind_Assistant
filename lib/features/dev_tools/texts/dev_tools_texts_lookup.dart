import '../../../core/constants/app_languages.dart';
import 'dev_tools_texts.dart';
import 'dev_tools_texts_ar.dart';
import 'dev_tools_texts_en.dart';

DevToolsTexts devToolsTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicDevToolsTexts
    : englishDevToolsTexts;
