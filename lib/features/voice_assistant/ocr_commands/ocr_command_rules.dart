import '../../ocr/contracts/reading_status.dart';
import 'ocr_command_ids.dart';
import 'ocr_command_rule.dart';

const Set<ReadingStatus> _active = {
  ReadingStatus.reading,
  ReadingStatus.paused,
};

/// Each command and the reading states where it makes sense
List<OcrCommandRule> ocrCommandRules({required void Function() cancelFlow}) => [
  OcrCommandRule(
    id: OcrCommandIds.read,
    allowed: const {ReadingStatus.ready, ReadingStatus.finished},
    act: (reading) => reading.start(),
  ),
  OcrCommandRule(
    id: OcrCommandIds.pause,
    allowed: const {ReadingStatus.reading},
    act: (reading) => reading.pause(),
    confirm: (texts) => texts.paused,
  ),
  OcrCommandRule(
    id: OcrCommandIds.resume,
    allowed: const {ReadingStatus.paused},
    act: (reading) => reading.resume(),
  ),
  OcrCommandRule(
    id: OcrCommandIds.repeat,
    allowed: const {..._active, ReadingStatus.finished},
    act: (reading) => reading.repeat(),
  ),
  OcrCommandRule(
    id: OcrCommandIds.nextLine,
    allowed: _active,
    act: (reading) => reading.nextLine(),
  ),
  OcrCommandRule(
    id: OcrCommandIds.cancel,
    allowed: ReadingStatus.values.toSet(),
    act: (reading) async {
      cancelFlow();
      await reading.cancel();
    },
    confirm: (texts) => texts.cancelled,
  ),
];
