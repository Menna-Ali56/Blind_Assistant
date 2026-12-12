import '../../../../core/constants/app_languages.dart';
import 'obstacle_texts.dart';
import 'obstacle_texts_ar.dart';
import 'obstacle_texts_en.dart';

ObstacleTexts obstacleTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicObstacleTexts
    : englishObstacleTexts;
