import '../flow/navigation_phrase.dart';
import 'navigation_flow_texts.dart';

const NavigationFlowTexts arabicNavigationFlowTexts = NavigationFlowTexts(
  phrases: {
    NavigationPhrase.loadingDestinations: 'جَارِي تَحْمِيل الأَمَاكِن',
    NavigationPhrase.chooseDestination: 'اِخْتَر وِجْهَتَك',
    NavigationPhrase.noDestinations: 'لَا تُوجَد أَمَاكِن مُتَاحَة الآن',
    NavigationPhrase.askStart:
        'اِمْسَح الْكُود الْقَرِيب مِنْك لِتَحْدِيد مَكَانِك',
    NavigationPhrase.loadingRoute: 'جَارِي حِسَاب الْمَسَار',
    NavigationPhrase.routeIntro:
        'الْمَسَار إِلَى {destination} مِن {start}. الْمَسَافَة حَوَالَي {meters} مِتْر. عَدَد الْخُطُوَات {steps}',
    NavigationPhrase.step: 'الْخُطْوَة {index} مِن {total}. {instruction}',
    NavigationPhrase.firstStepNotice: 'هَذِه أَوَّل خُطْوَة',
    NavigationPhrase.waitForStep:
        'اِنْتَظِر حَتَّى تُنْهِي هَذِه الْخُطْوَة ثُمَّ اُطْلُب الْخُطْوَة التَّالِيَة',
    NavigationPhrase.arrived: 'وَصَلْت إِلَى {destination}',
    NavigationPhrase.cancelled: 'تَمَّ إِلْغَاء الإِرْشَاد',
    NavigationPhrase.savedRoute:
        'هَذَا مَسَار مَحْفُوظ لِأَنَّه لَا يُوجَد اتِّصَال بِالإِنْتَرْنِت',
    NavigationPhrase.savedRouteOld:
        'هَذَا مَسَار مَحْفُوظ مِن مُدَّة، وَقَد يَكُون تَغَيَّر',
    NavigationPhrase.noSavedRoute:
        'لَا يُوجَد اتِّصَال وَلَا مَسَار مَحْفُوظ لِهَذِه الرِّحْلَة',
  },
);
