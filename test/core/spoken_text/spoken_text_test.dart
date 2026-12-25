import 'package:baseer/core/spoken_text/arabic_marks.dart';
import 'package:baseer/core/spoken_text/spoken_numbers.dart';
import 'package:baseer/core/spoken_text/spoken_text.dart';
import 'package:flutter_test/flutter_test.dart';

String _plain(String text) => ArabicMarks.strip(spokenArabicOf(text));

void main() {
  test('a closed ta is h at the end and t before its owner', () {
    expect(_plain('الصورة'), 'الصوره');
    expect(_plain('صورة جديدة'), 'صوره گديده');
    expect(_plain('قيمة الورقة'), 'قيمت الورقه');
    expect(_plain('إعادة المحاولة'), 'إعادت المحاوله');
    expect(_plain('إعادة، المحاولة'), 'إعاده، المحاوله');
  });

  test('money is said as Egyptians say it', () {
    for (final (text, spoken) in const [
      ('جنيه واحد', 'گنيه واحد'),
      ('جنيهان', 'اتنين گنيه'),
      ('5 جنيهات', 'خمسه گنيه'),
      ('20 جنيه', 'عشرين گنيه'),
      ('100 جنيه', 'ميت گنيه'),
      ('200 جنيه', 'ميتين گنيه'),
      ('300 جنيه', 'تلتميت گنيه'),
      ('٥٠ جنيه', 'خمسين گنيه'),
    ]) {
      expect(_plain(text), spoken, reason: text);
    }
  });

  test('distances and times are said in words', () {
    expect(_plain('15 متر'), 'خمستاشر متر');
    expect(_plain('منذ 2 ساعة'), 'منذ ساعتين');
    expect(_plain('منذ 5 دقيقة'), 'منذ خمس دقايق');
    expect(_plain('الحاجات الجديدة'), 'الحاگات الگديده');
    expect(_plain('منذ 1 دقيقة.'), 'منذ دقيقه واحده.');
    expect(_plain('منذ 2 دقيقة.'), 'منذ دقيقتين.');
    expect(_plain('بعد حوالي 1 متر.'), 'بعد حوالي متر واحد.');
    expect(_plain('منذ 30 دقيقة'), 'منذ تلاتين دقيقه');
  });

  test('every number has words and no digit is left', () {
    for (var value = 0; value < 200000; value += value < 2100 ? 1 : 997) {
      final said = SpokenNumbers.words('$value');
      expect(RegExp('[0-9]').hasMatch(said), isFalse);
      expect(said.trim(), isNotEmpty);
    }
    String plain(String digits) =>
        ArabicMarks.strip(SpokenNumbers.words(digits));
    expect(plain('125'), 'مية خمسة وعشرين');
    expect(plain('1250'), 'ألف ميتين وخمسين');
    expect(plain('1999'), 'ألف تسعمية تسعة وتسعين');
    expect(plain('3005'), 'تلات تلاف وخمسة');
    expect(plain('2.5'), 'اتنين فاصل خمسة');
  });

  test('a phone number is read digit by digit', () {
    expect(_plain('0101'), 'صفر، واحد، صفر، واحد');
  });

  test('a word that is not known goes through and marks are put in order', () {
    expect(spokenArabicOf('زمخشري Hello'), 'زمخشري Hello');
    expect(
      spokenArabicOf('زم\u064E\u0651خ'),
      'زم\u0651\u064Eخ',
      reason: 'the voice loses a vowel written before the doubling mark',
    );
  });
}
