import '../../../../core/constants/app_languages.dart';
import 'detection_texts.dart';
import 'detection_texts_ar.dart';
import 'detection_texts_en.dart';

DetectionTexts detectionTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicDetectionTexts
    : englishDetectionTexts;
