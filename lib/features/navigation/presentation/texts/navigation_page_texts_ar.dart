import 'navigation_page_texts.dart';

const NavigationPageTexts arabicNavigationPageTexts = NavigationPageTexts(
  title: 'المِلَاحَة الدَّاخِلِيَّة',
  idleMessage: 'المِلَاحَة الدَّاخِلِيَّة مِش شَغَّالَة.',
  loadingMessage: 'اِسْتَنَّى لَحْظَة.',
  chooseMessage: 'اِخْتَار وِجْهَتَك.',
  scanMessage: 'اِمْسَح الكُود القَرِيب مِنَّك لِتَحْدِيد مَكَانَك.',
  arrivedMessage: 'وَصَلْت إِلَى ${NavigationPageTexts.placeSlot}.',
  stepTemplate:
      'الخُطْوَة ${NavigationPageTexts.indexSlot} مِن ${NavigationPageTexts.totalSlot}. ${NavigationPageTexts.instructionSlot}',
  startAction: 'اِبْدَأ المِلَاحَة',
  scanAction: 'اِمْسَح كُود المَكَان',
  nextAction: 'الخُطْوَة اللِّي بَعْدَهَا',
  previousAction: 'الخُطْوَة اللِّي فَاتَت',
  repeatAction: 'كَرِّر الخُطْوَة',
  changeAction: 'غَيِّر الوِجْهَة',
  retryAction: 'حَاوِل تَانِي',
  cancelAction: 'أَلْغِي المِلَاحَة',
  listIntro: 'تَقْدَر تَقُول',
  listItemTemplate:
      'الوِجْهَة ${NavigationPageTexts.numberSlot} لِـ ${NavigationPageTexts.nameSlot}',
  ordinals: [
    'الأُولَى',
    'التَّانْيَة',
    'التَّالْتَة',
    'الرَّابْعَة',
    'الخَامْسَة',
  ],
);
