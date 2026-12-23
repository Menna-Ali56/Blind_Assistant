import '../../domain/entities/object_mention.dart';
import '../cubit/detection_stage.dart';
import 'detection_texts.dart';
import 'object_labels_ar.dart';

const DetectionTexts arabicDetectionTexts = DetectionTexts(
  title: 'إيه اللي قدامي',
  obstaclesTitle: 'تنبيه العوائق',
  warningsOn: 'تَنْبِيه العَوَائِق يَعْمَل الآن.',
  previewLabel: 'عرض الكاميرا',
  stopAction: 'إيقاف',
  pauseAction: 'إيقاف مؤقت',
  resumeAction: 'كمّل',
  pausedMessage: 'تَم الإِيقَاف مُؤَقَّتًا. قُل كَمِّل الكَشْف لِلمُتَابَعَة.',
  startAction: 'ابدأ تاني',
  hubHint: 'وجّه الكاميرا قدامك وأنا هقولك الحاجات اللي شايفها ومكانها.',
  hubAction: 'ابدأ',
  nothingSeen: 'لَا أَرَى شَيْئًا وَاضِحًا.',
  tooDark:
      'المَكَان مُظْلِم وَلَا أَرَى جَيِّدًا. لَا تَعْتَمِد عَلَيَّ هُنَا.',
  sureTemplate: '${DetectionTexts.objectSlot} ${DetectionTexts.sideSlot}',
  maybeTemplate:
      'غَالِبًا ${DetectionTexts.objectSlot} ${DetectionTexts.sideSlot}',
  joiner: '، ',
  sides: {
    ObjectSide.left: 'عَلَى اليَسَار',
    ObjectSide.ahead: 'أَمَامَك',
    ObjectSide.right: 'عَلَى اليَمِين',
  },
  labels: arabicObjectLabels,
  messages: {
    DetectionStage.loading:
        'جَارٍ تَجْهِيز الكَامِيرَا. حَرِّك الهَاتِف بِبُطْء.',
    DetectionStage.running: 'جَارٍ البَحْث عَن الأَشْيَاء أَمَامَك.',
    DetectionStage.modelMissing:
        'نَمُوذَج التَّعَرُّف عَلَى الأَشْيَاء غَيْر مَوْجُود عَلَى الهَاتِف.',
    DetectionStage.failed:
        'تَوَقَّف التَّعَرُّف عَلَى الأَشْيَاء. اضْغَط ابْدَأ مَرَّة أُخْرَى.',
    DetectionStage.stopped: 'تَم إِيقَاف التَّعَرُّف عَلَى الأَشْيَاء.',
  },
);
