import '../cubit/qr_scan_stage.dart';

class QrScannerTexts {
  const QrScannerTexts({
    required this.title,
    required this.previewLabel,
    required this.cancelAction,
    required this.retryAction,
    required this.hint,
    required this.invalid,
    required this.foundTemplate,
    required this.foundPlain,
    required this.messages,
  });

  static const String placeSlot = '{place}';

  final String title;
  final String previewLabel;
  final String cancelAction;
  final String retryAction;
  final String hint;
  final String invalid;
  final String foundTemplate;
  final String foundPlain;
  final Map<QrScanStage, String> messages;

  String spoken(QrScanStage stage) => messages[stage] ?? '';

  String found(String? label) => label == null || label.isEmpty
      ? foundPlain
      : foundTemplate.replaceAll(placeSlot, label);
}
