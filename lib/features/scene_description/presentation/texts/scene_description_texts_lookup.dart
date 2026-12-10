import 'scene_description_texts.dart';
import 'scene_description_texts_ar.dart';
import 'scene_description_texts_en.dart';

SceneDescriptionTexts sceneDescriptionTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith('ar')
    ? arabicSceneDescriptionTexts
    : englishSceneDescriptionTexts;
