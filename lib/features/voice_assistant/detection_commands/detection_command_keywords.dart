import '../domain/catalog/command_catalog.dart';
import '../domain/entities/command_locale.dart';
import 'detection_command_ids.dart';

KeywordGroup _group(String id, List<String> ar, List<String> en) =>
    KeywordGroup(
      id: id,
      phrases: {CommandLocale.arEg: ar, CommandLocale.enUs: en},
    );

/// Said while the detection screen is open, two words so one common word
/// never fires a command
final List<KeywordGroup> detectionKeywordGroups = [
  _group(
    DetectionCommandIds.start,
    const ['ابدا الكشف'],
    const ['start detection'],
  ),
  _group(
    DetectionCommandIds.pause,
    const ['وقف الكشف'],
    const ['pause detection'],
  ),
  _group(
    DetectionCommandIds.resume,
    const ['كمل الكشف'],
    const ['resume detection'],
  ),
  _group(DetectionCommandIds.repeat, const ['قول تاني'], const ['say again']),
  _group(
    DetectionCommandIds.stop,
    const ['اقفل الكشف', 'الغي الكشف'],
    const ['stop detection', 'cancel detection'],
  ),
];
