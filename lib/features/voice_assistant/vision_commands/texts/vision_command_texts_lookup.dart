import 'vision_command_texts.dart';
import 'vision_command_texts_ar.dart';
import 'vision_command_texts_en.dart';

VisionCommandTexts visionCommandTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith('ar')
    ? arabicVisionCommandTexts
    : englishVisionCommandTexts;
