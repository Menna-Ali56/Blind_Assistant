import '../../domain/entities/object_mention.dart';
import '../cubit/detection_stage.dart';
import 'detection_texts.dart';
import 'object_labels_en.dart';

const DetectionTexts englishDetectionTexts = DetectionTexts(
  title: 'What is in front of me',
  obstaclesTitle: 'Obstacle warnings',
  warningsOn: 'Obstacle warnings are on.',
  previewLabel: 'Camera view',
  stopAction: 'Stop',
  pauseAction: 'Pause',
  resumeAction: 'Resume',
  pausedMessage: 'Paused. Say resume detection to continue.',
  startAction: 'Start again',
  hubHint: 'Point the camera ahead and I will tell you what I see and where.',
  hubAction: 'Start',
  nothingSeen: 'I do not see anything clear.',
  tooDark: 'It is dark and I can not see well. Do not rely on me here.',
  sureTemplate: '${DetectionTexts.objectSlot} ${DetectionTexts.sideSlot}',
  maybeTemplate:
      'maybe a ${DetectionTexts.objectSlot} ${DetectionTexts.sideSlot}',
  joiner: ', ',
  sides: {
    ObjectSide.left: 'on your left',
    ObjectSide.ahead: 'ahead',
    ObjectSide.right: 'on your right',
  },
  labels: englishObjectLabels,
  messages: {
    DetectionStage.loading: 'Getting the camera ready. Move the phone slowly.',
    DetectionStage.running: 'Looking for things in front of you.',
    DetectionStage.modelMissing: 'The object model is not on this phone.',
    DetectionStage.failed: 'Object detection stopped. Tap start again.',
    DetectionStage.stopped: 'Object detection stopped.',
  },
);
