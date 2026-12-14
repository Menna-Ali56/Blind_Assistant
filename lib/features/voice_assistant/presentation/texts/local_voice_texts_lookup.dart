import '../../../../core/constants/app_languages.dart';
import 'local_voice_texts.dart';
import 'local_voice_texts_ar.dart';
import 'local_voice_texts_en.dart';

LocalVoiceTexts localVoiceTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicLocalVoiceTexts
    : englishLocalVoiceTexts;
