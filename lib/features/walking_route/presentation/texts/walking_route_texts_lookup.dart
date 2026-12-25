import '../../../../core/constants/app_languages.dart';
import 'walking_route_texts.dart';
import 'walking_route_texts_ar.dart';
import 'walking_route_texts_en.dart';

WalkingRouteTexts walkingRouteTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicWalkingRouteTexts
    : englishWalkingRouteTexts;
