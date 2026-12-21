import '../../../../core/constants/app_languages.dart';
import 'guidance_command_texts.dart';
import 'guidance_command_texts_ar.dart';
import 'guidance_command_texts_en.dart';

GuidanceCommandTexts guidanceCommandTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicGuidanceCommandTexts
    : englishGuidanceCommandTexts;
