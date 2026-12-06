abstract final class AppLanguages {
  static const String arabic = 'ar';
  static const String english = 'en';
  static const String arabicLocale = 'ar-EG';
  static const String englishLocale = 'en-US';

  static String localeOf(String languageCode) =>
      languageCode.toLowerCase().startsWith(arabic)
      ? arabicLocale
      : englishLocale;
}
