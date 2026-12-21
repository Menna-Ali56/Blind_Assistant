import '../cubit/qr_scan_stage.dart';
import 'qr_scanner_texts.dart';

const QrScannerTexts arabicQrScannerTexts = QrScannerTexts(
  title: 'مَسْح كُود المَكَان',
  previewLabel: 'عَرْض الكَامِيرَا',
  cancelAction: 'إِلْغَاء',
  retryAction: 'اِمْسَح تَانِي',
  hint:
      'لِسَّه مَلْقِيتْش كُود. ثَبِّت المَوْبَايِل عَلَى بُعْد ذِرَاع مِنْ الكُود.',
  invalid: 'الكُود ده مِش كُود مَكَان. جَرِّب كُود تَانِي.',
  foundTemplate: 'تَمَّ تَحْدِيد المَكَان. ${QrScannerTexts.placeSlot}',
  foundPlain: 'تَمَّ قِرَاءَة كُود المَكَان.',
  messages: {
    QrScanStage.opening: 'جَارِي تَجْهِيز الكَامِيرَا.',
    QrScanStage.scanning:
        'وَجِّه الكَامِيرَا لِلكُود القَرِيب مِنَّك وَحَرِّكْهَا بِبُطْء.',
    QrScanStage.timedOut: 'مَلْقِيتْش كُود. اِضْغَط اِمْسَح تَانِي.',
    QrScanStage.failed: 'الكَامِيرَا وَقَفَت. اِضْغَط اِمْسَح تَانِي.',
  },
);
