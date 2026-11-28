import '../../ocr/contracts/reading_controller.dart';
import '../../ocr/contracts/reading_status.dart';
import 'texts/ocr_command_texts.dart';

typedef ReadingAction = Future<void> Function(ReadingController reading);

class OcrCommandRule {
  const OcrCommandRule({
    required this.id,
    required this.allowed,
    required this.act,
    this.confirm,
  });

  final String id;
  final Set<ReadingStatus> allowed;
  final ReadingAction act;
  final String Function(OcrCommandTexts texts)? confirm;
}
