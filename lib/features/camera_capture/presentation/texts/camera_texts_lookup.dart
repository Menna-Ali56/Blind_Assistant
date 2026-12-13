import '../../../../core/constants/app_languages.dart';
import 'camera_texts.dart';
import 'camera_texts_ar.dart';
import 'camera_texts_en.dart';

CameraTexts cameraTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicCameraTexts
    : englishCameraTexts;
