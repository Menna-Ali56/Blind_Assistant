import '../../domain/entities/camera_subject.dart';
import '../cubit/camera_stage.dart';
import 'camera_texts.dart';

const CameraTexts englishCameraTexts = CameraTexts(
  title: 'Camera',
  previewLabel: 'Camera view',
  reviewLabel: 'Captured photo',
  captureAction: 'Capture photo',
  retakeAction: 'Retake',
  useAction: 'Use photo',
  nextPageAction: 'Add next page',
  nextPageHint: 'Tap add next page if there are more pages.',
  retryAction: 'Try again',
  messages: {
    CameraStage.opening: 'Opening the camera.',
    CameraStage.capturing: 'Taking the photo. Stay still.',
    CameraStage.review:
        'The photo is taken. Tap use photo to continue or retake to try '
        'again.',
    CameraStage.accepted: 'Using this photo.',
    CameraStage.openFailed: 'The camera could not start. Tap try again.',
    CameraStage.captureFailed: 'The photo could not be taken. Tap try again.',
  },
  ready: {
    CameraSubject.text:
        'The camera is ready. Hold the phone steady and point it at the '
        'text. Then tap the capture photo button.',
    CameraSubject.currency:
        'The camera is ready. Lay the note flat and point the phone at it. '
        'Then tap the capture photo button.',
    CameraSubject.scene:
        'The camera is ready. Hold the phone up and point it at the place in '
        'front of you. Then tap the capture photo button.',
  },
);
