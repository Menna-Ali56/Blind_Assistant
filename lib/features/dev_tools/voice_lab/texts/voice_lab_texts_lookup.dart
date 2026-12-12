import '../../../../core/constants/app_languages.dart';
import 'voice_lab_texts.dart';
import 'voice_lab_texts_ar.dart';
import 'voice_lab_texts_en.dart';

VoiceLabTexts voiceLabTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicVoiceLabTexts
    : englishVoiceLabTexts;
