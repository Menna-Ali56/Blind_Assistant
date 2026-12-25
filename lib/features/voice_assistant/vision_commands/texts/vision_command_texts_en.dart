import '../../../../core/inference/mobile_action.dart';
import '../vision_command_spec.dart';
import 'vision_command_texts.dart';

final VisionCommandTexts englishVisionCommandTexts = VisionCommandTexts(
  notReady: 'This feature is not ready yet.',
  offlineTemplate: '${VisionCommandTexts.featureSlot} needs the internet.',
  offlineHint: 'Without internet you can say what is in front of me.',
  consentTemplate:
      '${VisionCommandTexts.featureSlot} sends a photo to the server and '
      'needs your consent. Opening the settings, turn it on under privacy.',
  names: {
    VisionCommandIds.whatInFront: 'Object detection',
    MobileAction.openCameraObstacle.code: 'Object detection',
    MobileAction.openCameraDescribe.code: 'Scene description',
    MobileAction.openCameraCurrency.code: 'Money recognition',
  },
  defaultName: 'This feature',
);
