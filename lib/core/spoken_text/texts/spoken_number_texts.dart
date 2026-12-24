/// Egyptian number words with their full marks
abstract final class SpokenNumberTexts {
  static const List<String> small = [
    'صِفْرْ',
    'وَاحِدْ',
    'اِتْنِينْ',
    'تَلَاتَة',
    'أَرْبَعَة',
    'خَمْسَة',
    'سِتَّة',
    'سَبْعَة',
    'تَمَانْيَة',
    'تِسْعَة',
    'عَشَرَة',
    'حِدَاشَرْ',
    'اِتْنَاشَرْ',
    'تَلَتَّاشَرْ',
    'أَرْبَعْتَاشَرْ',
    'خَمَسْتَاشَرْ',
    'سِتَّاشَرْ',
    'سَبَعْتَاشَرْ',
    'تَمَنْتَاشَرْ',
    'تِسَعْتَاشَرْ',
  ];
  static const List<String> tens = [
    'عِشْرِينْ',
    'تَلَاتِينْ',
    'أَرْبِعِينْ',
    'خَمْسِينْ',
    'سِتِّينْ',
    'سَبْعِينْ',
    'تَمَانِينْ',
    'تِسْعِينْ',
  ];
  static const List<String> hundreds = [
    'مِيَّة',
    'مِيتِينْ',
    'تُلْتُمِيَّة',
    'رُبْعُمِيَّة',
    'خُمْسُمِيَّة',
    'سُتُّمِيَّة',
    'سُبْعُمِيَّة',
    'تُمْنُمِيَّة',
    'تُسْعُمِيَّة',
  ];

  /// Three to ten before a counted thing
  static const List<String> counted = [
    'تَلَاتْ',
    'أَرْبَعْ',
    'خَمَسْ',
    'سِتّْ',
    'سَبَعْ',
    'تَمَنْ',
    'تِسَعْ',
    'عَشَرْ',
  ];
  static const String thousand = 'أَلْفْ';
  static const String twoThousand = 'أَلْفِينْ';
  static const String thousands = 'تَلَافْ';
  static const String and = 'وِ';
  static const String point = 'فَاصِلْ';
  static const String digitPause = '، ';
  static const String percent = 'فِي المِيَّة';

  /// Ends of a hundred alone and of a hundred before a thing
  static const String hundredEnd = 'مِيَّة';
  static const String hundredBefore = 'مِيتْ';

  /// Money and distance keep one form after every number but one
  static const Set<String> measures = {'جنيه', 'جنيهات', 'متر', 'ألف'};

  /// One of a thing is said after its name
  static const Map<String, String> single = {
    'متر': 'مِتْرْ وَاحِدْ',
    'دقيقة': 'دَقِيقَة وَاحْدَة',
    'ساعة': 'سَاعَة وَاحْدَة',
    'يوم': 'يُومْ وَاحِدْ',
  };

  /// Two and three to ten of a thing
  static const Map<String, ({String two, String many})> timeUnits = {
    'دقيقة': (two: 'دِقِيقْتِينْ', many: 'دَقَايِقْ'),
    'ساعة': (two: 'سَاعْتِينْ', many: 'سَاعَاتْ'),
    'يوم': (two: 'يُومِينْ', many: 'أَيَّامْ'),
  };
}
