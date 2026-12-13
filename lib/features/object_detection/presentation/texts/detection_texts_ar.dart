import '../../domain/entities/object_mention.dart';
import '../cubit/detection_stage.dart';
import 'detection_texts.dart';
import 'object_labels_ar.dart';

const DetectionTexts arabicDetectionTexts = DetectionTexts(
  title: 'إيه اللي قدامي',
  previewLabel: 'عرض الكاميرا',
  stopAction: 'إيقاف',
  pauseAction: 'إيقاف مؤقت',
  resumeAction: 'كمّل',
  pausedMessage: 'وقفت مؤقتًا. قول كمل الكشف عشان أكمل.',
  startAction: 'ابدأ تاني',
  hubHint: 'وجّه الكاميرا قدامك وأنا هقولك الحاجات اللي شايفها ومكانها.',
  hubAction: 'ابدأ',
  nothingSeen: 'مش شايف حاجة واضحة.',
  sureTemplate: '${DetectionTexts.objectSlot} ${DetectionTexts.sideSlot}',
  maybeTemplate:
      'غالبًا ${DetectionTexts.objectSlot} ${DetectionTexts.sideSlot}',
  joiner: '، ',
  sides: {
    ObjectSide.left: 'على الشمال',
    ObjectSide.ahead: 'قدامك',
    ObjectSide.right: 'على اليمين',
  },
  labels: arabicObjectLabels,
  messages: {
    DetectionStage.loading: 'بجهز الكاميرا. حرك الموبايل بالراحة.',
    DetectionStage.running: 'بدور على الحاجات اللي قدامك.',
    DetectionStage.modelMissing:
        'موديل التعرف على الحاجات مش موجود على الموبايل.',
    DetectionStage.failed: 'التعرف على الحاجات وقف. اضغط ابدأ تاني.',
    DetectionStage.stopped: 'وقفت التعرف على الحاجات.',
  },
);
