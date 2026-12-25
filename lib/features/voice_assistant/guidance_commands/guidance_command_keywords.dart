import '../domain/catalog/command_catalog.dart';
import '../domain/entities/command_locale.dart';
import 'guidance_command_ids.dart';

KeywordGroup _group(
  String id,
  List<String> ar,
  List<String> en, [
  Map<String, String> slots = const {},
]) => KeywordGroup(
  id: id,
  phrases: {CommandLocale.arEg: ar, CommandLocale.enUs: en},
  slots: slots,
);

KeywordGroup _pick(int number, String ar, String en) => _group(
  GuidanceCommandIds.pick,
  ['الوجهة $ar'],
  ['destination $en'],
  {GuidanceCommandSlots.number: '$number'},
);

/// Two words each so one common word never fires a command. "indoor
/// navigation" is already listed with the camera phrases.
final List<KeywordGroup> guidanceKeywordGroups = [
  _group(
    GuidanceCommandIds.start,
    const ['ابدا الملاحة', 'ابدا التوجيه'],
    const ['start navigation', 'start guidance'],
  ),
  _group(
    GuidanceCommandIds.walk,
    const ['طريق المشي', 'وصلني لمكان'],
    const ['walking directions', 'walking route'],
  ),
  _group(
    GuidanceCommandIds.next,
    const ['الخطوة التالية', 'الخطوة اللي بعدها'],
    const ['next step'],
  ),
  _group(
    GuidanceCommandIds.previous,
    const ['الخطوة السابقة', 'الخطوة اللي فاتت'],
    const ['previous step', 'last step'],
  ),
  _group(
    GuidanceCommandIds.repeat,
    const ['كرر الخطوة', 'اعد الخطوة'],
    const ['repeat step'],
  ),
  _group(
    GuidanceCommandIds.scan,
    const ['امسح الكود', 'صور الكود'],
    const ['scan code', 'scan location'],
  ),
  _pick(1, 'الاولى', 'one'),
  _pick(2, 'التانية', 'two'),
  _pick(3, 'التالتة', 'three'),
  _pick(4, 'الرابعة', 'four'),
  _pick(5, 'الخامسة', 'five'),
  _group(
    GuidanceCommandIds.change,
    const ['غير الوجهة'],
    const ['change destination'],
  ),
  _group(
    GuidanceCommandIds.retry,
    const ['اعد المحاولة'],
    const ['retry navigation'],
  ),
  _group(
    GuidanceCommandIds.cancel,
    const ['الغي الملاحة', 'اقفل الملاحة'],
    const ['cancel navigation', 'stop navigation'],
  ),
];
