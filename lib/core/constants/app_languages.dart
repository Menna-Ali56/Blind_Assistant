import 'dart:ui' show Locale;

/// Languages the user can choose, Arabic is the first and the default
enum AppLanguage {
  arabic(AppLanguages.arabic),
  english(AppLanguages.english);

  const AppLanguage(this.code);

  final String code;

  AppLanguage get next => values[(index + 1) % values.length];
}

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
