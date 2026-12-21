import '../cubit/qr_scan_stage.dart';
import 'qr_scanner_texts.dart';

const QrScannerTexts englishQrScannerTexts = QrScannerTexts(
  title: 'Scan location code',
  previewLabel: 'Camera view',
  cancelAction: 'Cancel',
  retryAction: 'Scan again',
  hint:
      'Still no code. Hold the phone steady about an arm length from the code.',
  invalid: 'This code is not a location code. Try another one.',
  foundTemplate: 'Location found. ${QrScannerTexts.placeSlot}',
  foundPlain: 'Location code found.',
  messages: {
    QrScanStage.opening: 'Getting the camera ready.',
    QrScanStage.scanning:
        'Point the camera at the code near you and move slowly.',
    QrScanStage.timedOut: 'I could not find a code. Tap scan again to retry.',
    QrScanStage.failed: 'The camera stopped. Tap scan again to retry.',
  },
);
