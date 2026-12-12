import '../../../../core/constants/app_languages.dart';
import 'server_address_texts.dart';
import 'server_address_texts_ar.dart';
import 'server_address_texts_en.dart';

ServerAddressTexts serverAddressTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicServerAddressTexts
    : englishServerAddressTexts;
