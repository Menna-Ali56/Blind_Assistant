import '../../../../core/constants/app_languages.dart';
import 'qr_scanner_texts.dart';
import 'qr_scanner_texts_ar.dart';
import 'qr_scanner_texts_en.dart';

QrScannerTexts qrScannerTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicQrScannerTexts
    : englishQrScannerTexts;
