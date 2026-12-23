import '../../../../core/constants/app_languages.dart';
import 'photo_question_texts.dart';
import 'photo_question_texts_ar.dart';
import 'photo_question_texts_en.dart';

PhotoQuestionTexts photoQuestionTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicPhotoQuestionTexts
    : englishPhotoQuestionTexts;
