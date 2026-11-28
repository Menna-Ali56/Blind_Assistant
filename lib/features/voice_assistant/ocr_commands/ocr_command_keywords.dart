import '../domain/catalog/command_catalog.dart';
import '../domain/entities/command_locale.dart';
import 'ocr_command_ids.dart';

KeywordGroup _group(String id, List<String> ar, List<String> en) =>
    KeywordGroup(
      id: id,
      phrases: {CommandLocale.arEg: ar, CommandLocale.enUs: en},
    );

/// Two word phrases only so a single common word never fires a command
final List<KeywordGroup> ocrKeywordGroups = [
  _group(OcrCommandIds.read, const ['ابدا القراءة'], const ['start reading']),
  _group(
    OcrCommandIds.pause,
    const ['وقف مؤقت', 'استنى شويه'],
    const ['pause reading'],
  ),
  _group(OcrCommandIds.resume, const ['كمل القراءة'], const ['resume reading']),
  _group(
    OcrCommandIds.repeat,
    const ['كرر السطر', 'اعد السطر'],
    const ['repeat line'],
  ),
  _group(
    OcrCommandIds.nextLine,
    const ['السطر التالي', 'السطر الجاي'],
    const ['next line'],
  ),
  _group(
    OcrCommandIds.cancel,
    const ['الغي القراءة', 'اقفل القراءة'],
    const ['cancel reading', 'stop reading'],
  ),
];
