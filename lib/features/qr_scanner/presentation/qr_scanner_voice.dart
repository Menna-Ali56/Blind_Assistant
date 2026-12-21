import '../../../core/output/output.dart';
import '../data/qr_scanner_settings.dart';
import '../domain/entities/qr_location.dart';
import 'cubit/qr_scan_stage.dart';
import 'texts/qr_scanner_texts.dart';
import 'texts/qr_scanner_texts_lookup.dart';

/// Speaks the scanner progress through the shared output queue
class QrScannerVoice {
  const QrScannerVoice({required this.output, required this.languageCode});

  final OutputCoordinator output;
  final String Function() languageCode;

  QrScannerTexts get texts => qrScannerTextsFor(languageCode());

  void stage(QrScanStage stage) {
    if (stage == QrScanStage.idle || stage == QrScanStage.found) return;
    final urgent = stage == QrScanStage.failed || stage == QrScanStage.timedOut;
    _submit(texts.spoken(stage), urgent: urgent);
  }

  void hint() => _submit(texts.hint);

  void invalid() => _submit(texts.invalid);

  void found(QrLocation location) =>
      _submit(texts.found(location.label), haptic: OutputHaptic.heavy);

  void cancel() => output.cancelOwner(QrScannerSettings.ownerId);

  void _submit(
    String text, {
    bool urgent = false,
    OutputHaptic haptic = OutputHaptic.none,
  }) => output.submit(
    OutputMessage(
      text: text,
      languageCode: languageCode(),
      priority: urgent ? OutputPriority.high : OutputPriority.normal,
      haptic: haptic,
      ownerId: QrScannerSettings.ownerId,
    ),
  );
}
