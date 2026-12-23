import '../../domain/entities/home_quick_action.dart';
import 'home_texts.dart';

const HomeTexts arabicHomeTexts = HomeTexts(
  weekdays: [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ],
  months: [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ],
  dateSeparator: '، ',
  screenLabel: 'أهلًا بيك في بصير',
  settingsLabel: 'الإعدادات',
  settingsHint: 'الصوت وحجم الخط والخصوصية',
  morning: 'صباح الخير',
  afternoon: 'مساء الخير',
  evening: 'مساء الخير',
  assistantTitle: 'أقدر أساعدك في إيه؟',
  assistantSubtitle: 'اضغط واتكلم مع المساعد',
  quickActionsEyebrow: 'اختيارات سريعة',
  quickActionsTitle: 'اعرف اللي حواليك',
  notReady: 'مش متاحة دلوقتي',
  cards: {
    HomeCard.objects: HomeCardText(
      title: 'اعرف الأشياء',
      subtitle: 'اعرف إيه اللي قدامك',
    ),
    HomeCard.readText: HomeCardText(
      title: 'اقرأ نص',
      subtitle: 'ورق وعلب ولافتات',
    ),
    HomeCard.money: HomeCardText(
      title: 'اعرف الفلوس',
      subtitle: 'اعرف قيمة الورقة',
      hint: 'بيفتح الكاميرا ويقول قيمة الورقة',
    ),
    HomeCard.scene: HomeCardText(
      title: 'وصف المكان',
      subtitle: 'اسمع وصف للي حواليك',
      hint: 'بيفتح الكاميرا ويوصف المكان في كام جملة',
    ),
    HomeCard.safeWalk: HomeCardText(
      title: 'تنبيه العوائق',
      subtitle: 'تنبيه بالأشياء القريبة منك',
      hint: 'بيفتح الكاميرا وينبهك للحاجات اللي في طريقك',
    ),
    HomeCard.indoor: HomeCardText(
      title: 'الملاحة الداخلية',
      subtitle: 'امسح الكود واسمع الخطوات',
      hint: 'بيفتح الملاحة الداخلية. اختار مكان وبعدها امسح الكود القريب.',
    ),
    HomeCard.walkTo: HomeCardText(
      title: 'امشي لمكان',
      subtitle: 'خطوات بالصوت للمشي بره',
      hint: 'بيفتح طريق المشي. اكتب اسم المكان وبعدها امشي مع الخطوات.',
    ),
  },
);
