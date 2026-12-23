import '../../../../core/constants/app_languages.dart';
import 'session_command_texts.dart';
import 'session_command_texts_ar.dart';
import 'session_command_texts_en.dart';

SessionCommandTexts sessionCommandTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicSessionCommandTexts
    : englishSessionCommandTexts;
