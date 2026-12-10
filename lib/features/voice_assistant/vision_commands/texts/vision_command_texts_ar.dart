import '../../../../core/inference/mobile_action.dart';
import '../vision_command_spec.dart';
import 'vision_command_texts.dart';

final VisionCommandTexts arabicVisionCommandTexts = VisionCommandTexts(
  notReady: 'الميزة دي لسه مش جاهزة.',
  offlineTemplate: '${VisionCommandTexts.featureSlot} محتاج إنترنت.',
  offlineHint: 'من غير نت تقدر تقول إيه اللي قدامي.',
  consentTemplate:
      '${VisionCommandTexts.featureSlot} بيبعت صورة للسيرفر ومحتاج موافقتك. '
      'هفتحلك صفحة الموافقة.',
  names: {
    VisionCommandIds.whatInFront: 'التعرف على اللي قدامك',
    MobileAction.openCameraObstacle.code: 'التعرف على اللي قدامك',
    MobileAction.openCameraDescribe.code: 'وصف المكان',
    MobileAction.openCameraCurrency.code: 'التعرف على الفلوس',
  },
  defaultName: 'الميزة دي',
);
