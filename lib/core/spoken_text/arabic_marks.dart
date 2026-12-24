/// The small marks above and below Arabic letters
abstract final class ArabicMarks {
  static final RegExp any = RegExp('[\u064B-\u0652\u0670]');
  static const String letters = '\u0621-\u063A\u0641-\u064A';
  static const String alef = '\u0627';
  static const String closedTa = '\u0629';
  static const String openTa = '\u062A';
  static const String jeem = '\u062C';

  /// The letter the voice reads as the hard g of Cairo
  static const String cairoJeem = '\u06AF';
  static const String ha = '\u0647';
  static const String kasra = '\u0650';
  static const String fatha = '\u064E';
  static const String sukun = '\u0652';

  static final RegExp _doubledAfterVowel = RegExp('([\u064B-\u0650])(\u0651)');

  static String strip(String text) => text.replaceAll(any, '');

  /// The voice drops a vowel that is written before the doubling mark
  static String ordered(String text) => text.replaceAllMapped(
    _doubledAfterVowel,
    (match) => '${match[2]}${match[1]}',
  );
}
