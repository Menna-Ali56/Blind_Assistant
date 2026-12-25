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

  /// Opening the camera is not told, the next sentence comes at once
  static const Set<QrScanStage> _silent = {
    QrScanStage.idle,
    QrScanStage.opening,
    QrScanStage.found,
  };

  void stage(QrScanStage stage) {
    if (_silent.contains(stage)) return;
    final isReply =
        stage == QrScanStage.failed || stage == QrScanStage.timedOut;
    _submit(texts.spoken(stage), isReply: isReply);
  }

  void hint() => _submit(texts.hint, isReply: false);

  void invalid() => _submit(texts.invalid);

  void found(QrLocation location) =>
      _submit(texts.found(location.label), haptic: OutputHaptic.heavy);

  void cancel() => output.cancelOwner(QrScannerSettings.ownerId);

  void _submit(
    String text, {
    bool isReply = true,
    OutputHaptic haptic = OutputHaptic.none,
  }) => output.submit(
    OutputMessage(
      text: text,
      languageCode: languageCode(),
      priority: isReply ? OutputPriority.reply : OutputPriority.normal,
      haptic: haptic,
      ownerId: QrScannerSettings.ownerId,
    ),
  );
}
