import '../../../../core/constants/app_languages.dart';
import 'deletion_texts.dart';
import 'deletion_texts_ar.dart';
import 'deletion_texts_en.dart';

DeletionTexts deletionTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicDeletionTexts
    : englishDeletionTexts;
