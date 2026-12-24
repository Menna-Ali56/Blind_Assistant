import '../../../../core/inference/mobile_action.dart';
import '../vision_command_spec.dart';
import 'vision_command_texts.dart';

final VisionCommandTexts arabicVisionCommandTexts = VisionCommandTexts(
  notReady: 'هذه الميزة غير جاهزة بعد.',
  offlineTemplate: '${VisionCommandTexts.featureSlot} يحتاج إلى إنترنت.',
  offlineHint: 'بدون إنترنت قول إيه اللي قدامي.',
  consentTemplate:
      '${VisionCommandTexts.featureSlot} يرسل صورة إلى الخادم ويحتاج موافقتك. '
      'سأفتح الإعدادات، فعلها من الخصوصية.',
  names: {
    VisionCommandIds.whatInFront: 'التعرف على ما أمامك',
    MobileAction.openCameraObstacle.code: 'التعرف على ما أمامك',
    MobileAction.openCameraDescribe.code: 'وصف المكان',
    MobileAction.openCameraCurrency.code: 'التعرف على العملة',
  },
  defaultName: 'هذه الميزة',
);
