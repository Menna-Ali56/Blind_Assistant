import 'dart:ui' show Locale;

abstract final class AppLanguages {
  static const String arabic = 'ar';
  static const String english = 'en';
  static const String arabicLocale = 'ar-EG';
  static const String englishLocale = 'en-US';

  static const List<Locale> supportedLocales = [
    Locale(arabic),
    Locale(english),
  ];

  static String localeOf(String languageCode) =>
      languageCode.toLowerCase().startsWith(arabic)
      ? arabicLocale
      : englishLocale;
}
