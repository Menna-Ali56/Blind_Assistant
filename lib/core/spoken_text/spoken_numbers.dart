import 'texts/spoken_number_texts.dart';

/// Turns digits into Egyptian words
abstract final class SpokenNumbers {
  static const int _thousand = 1000;
  static const int _hundred = 100;
  static const int _twenty = 20;
  static const int _ten = 10;
  static const int _firstCounted = 3;

  /// A longer row of digits is a phone or an account number
  static const int _longestAmount = 6;

  static final RegExp _separator = RegExp('[.\u066B]');

  static String words(String digits) {
    final parts = digits.split(_separator);
    if (parts.length == 1) return _whole(digits);
    return [
      _whole(parts.first),
      SpokenNumberTexts.point,
      _whole(parts.last),
    ].join(' ');
  }

  /// [unit] is the plain word that follows the number
  static ({String number, String? unit}) counted(String digits, String unit) {
    final value = int.tryParse(digits);
    final time = SpokenNumberTexts.timeUnits[unit];
    final said = words(digits);
    if (value == null || (time == null && !_isMeasure(unit))) {
      return (number: said, unit: null);
    }
    final single = SpokenNumberTexts.single[unit];
    if (value == 1 && single != null) return (number: single, unit: '');
    if (time != null && value == 2) return (number: time.two, unit: '');
    if (time != null && value >= _firstCounted && value <= _ten) {
      final number = SpokenNumberTexts.counted[value - _firstCounted];
      return (number: number, unit: time.many);
    }
    return (number: _beforeThing(said), unit: null);
  }

  static bool _isMeasure(String unit) =>
      SpokenNumberTexts.measures.contains(unit);

  static String _beforeThing(String said) {
    const end = SpokenNumberTexts.hundredEnd;
    if (!said.endsWith(end)) return said;
    final start = said.substring(0, said.length - end.length);
    return '$start${SpokenNumberTexts.hundredBefore}';
  }

  static String _whole(String digits) {
    final isCode = digits.length > 1 && digits.startsWith('0');
    if (isCode || digits.length > _longestAmount) {
      return [
        for (final digit in digits.split(''))
          SpokenNumberTexts.small[int.parse(digit)],
      ].join(SpokenNumberTexts.digitPause);
    }
    return _amount(int.parse(digits));
  }

  static String _amount(int value) {
    if (value < _thousand) return _belowThousand(value);
    final rest = value % _thousand;
    return [
      _thousands(value ~/ _thousand),
      if (rest > 0) _joined(rest),
    ].join(' ');
  }

  /// The word for and comes only before the last piece
  static String _joined(int rest) {
    final hasMore = rest > _hundred && rest % _hundred != 0;
    final said = _belowThousand(rest);
    return hasMore ? said : '${SpokenNumberTexts.and}$said';
  }

  static String _thousands(int count) => switch (count) {
    1 => SpokenNumberTexts.thousand,
    2 => SpokenNumberTexts.twoThousand,
    >= _firstCounted && <= _ten =>
      '${SpokenNumberTexts.counted[count - _firstCounted]} '
          '${SpokenNumberTexts.thousands}',
    _ => '${_beforeThing(_belowThousand(count))} ${SpokenNumberTexts.thousand}',
  };

  static String _belowThousand(int value) {
    final rest = value % _hundred;
    if (value < _hundred) return _belowHundred(value);
    final hundred = SpokenNumberTexts.hundreds[value ~/ _hundred - 1];
    if (rest == 0) return hundred;
    final and = rest <= _twenty || rest % _ten == 0
        ? SpokenNumberTexts.and
        : '';
    return '$hundred $and${_belowHundred(rest)}';
  }

  static String _belowHundred(int value) {
    if (value < _twenty) return SpokenNumberTexts.small[value];
    final ten = SpokenNumberTexts.tens[value ~/ _ten - 2];
    final unit = value % _ten;
    if (unit == 0) return ten;
    return '${SpokenNumberTexts.small[unit]} ${SpokenNumberTexts.and}$ten';
  }
}
