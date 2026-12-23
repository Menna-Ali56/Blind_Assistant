import '../../../../core/consent/consent_scope.dart';
import 'consent_texts.dart';

const ConsentTexts arabicConsentTexts = ConsentTexts(
  labels: {
    ConsentScope.imageUpload: 'إِرْسَال الصُّوَر لِلسَّحَابَة',
    ConsentScope.audioUpload: 'إِرْسَال الصَّوْت لِلسَّحَابَة',
    ConsentScope.walkLocation: 'إِرْسَال مَوْقِعِك لِلخَادِم',
  },
  purposes: {
    ConsentScope.imageUpload:
        'يَسْمَح لِبَصِير بِإِرْسَال الصُّوَر عِنْد الحَاجَة لِقِرَاءَة المُسْتَنَدَات أَو وَصْف المَشْهَد '
        'أَو الإِجَابَة عَن سُؤَالِك.',
    ConsentScope.audioUpload:
        'يَسْمَح لِبَصِير بِإِرْسَال الصَّوْت لِفَهْم الأَسْئِلَة وَالمُحَادَثَات الأَكْثَر تَعْقِيدًا.',
    ConsentScope.walkLocation:
        'يَسْمَح لِبَصِير بِإِرْسَال مَوْقِعِك لِحِسَاب طَرِيق المَشْي فَقَط.',
  },
  title: 'موافقة الخصوصية',
  allowAction: 'سماح',
  notNowAction: 'ليس الآن',
  allowHint: 'اضْغَط عَلَى سَمَاح أَو لَيْس الآن لِلمُتَابَعَة.',
  doneMessage: 'تَم حِفْظ اخْتِيَارَات الخُصُوصِيَّة.',
);
