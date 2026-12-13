import '../../../../core/constants/app_languages.dart';
import 'detection_command_texts.dart';
import 'detection_command_texts_ar.dart';
import 'detection_command_texts_en.dart';

DetectionCommandTexts detectionCommandTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicDetectionCommandTexts
    : englishDetectionCommandTexts;
