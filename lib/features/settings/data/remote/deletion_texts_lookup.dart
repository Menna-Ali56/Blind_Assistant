import 'deletion_texts.dart';
import 'deletion_texts_ar.dart';
import 'deletion_texts_en.dart';

DeletionTexts deletionTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith('ar')
    ? arabicDeletionTexts
    : englishDeletionTexts;
