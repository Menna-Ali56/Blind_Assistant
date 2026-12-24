import '../../../../core/navigation/app_destination.dart';
import '../../detection_commands/detection_command_keywords.dart';
import '../../domain/catalog/catalog_entry.dart';
import '../../domain/catalog/command_catalog.dart';
import '../../domain/entities/command_locale.dart';
import '../../domain/entities/slot_keys.dart';
import '../../guidance_commands/guidance_command_keywords.dart';
import '../../navigation_commands/navigation_command_ids.dart';
import '../../ocr_commands/ocr_command_keywords.dart';
import '../../session_commands/session_command_ids.dart';
import '../../session_commands/session_command_keywords.dart';
import '../../settings_commands/language_keywords.dart';
import '../../settings_commands/settings_command_ids.dart';
import '../../settings_commands/speech_rate_keywords.dart';
import '../../vision_commands/vision_command_keywords.dart';
import 'camera_command_keywords.dart';

KeywordGroup _g(
  String id,
  List<String> ar,
  List<String> en, [
  Map<String, String> slots = const {},
]) => KeywordGroup(
  id: id,
  phrases: {CommandLocale.arEg: ar, CommandLocale.enUs: en},
  slots: slots,
);

List<KeywordGroup> _toggle(
  String id,
  List<String> ar,
  List<String> en,
  List<String> arOn,
  List<String> enOn,
  List<String> arOff,
  List<String> enOff,
) => [
  _g(id, ar, en),
  _g(id, arOn, enOn, const {SlotKeys.state: SlotKeys.on}),
  _g(id, arOff, enOff, const {SlotKeys.state: SlotKeys.off}),
];

abstract final class CommandKeywords {
  static const String wakeId = 'wake';

  static final List<KeywordGroup> table = [
    _g(wakeId, const ['يا بصير'], const ['hey baseer']),
    _g(
      openCommandId(AppDestination.home.name),
      const ['الرئيسية', 'افتح الرئيسية'],
      const ['open home', 'go home'],
    ),
    _g(
      openCommandId(AppDestination.read.name),
      const ['القراءة', 'افتح القراءة'],
      const ['open read', 'open reading'],
    ),
    _g(
      openCommandId(AppDestination.detect.name),
      const ['الاكتشاف', 'افتح الكشف'],
      const ['open detect', 'open detection'],
    ),
    _g(
      openCommandId(AppDestination.assistant.name),
      const ['المساعد', 'افتح المساعد'],
      const ['open assistant'],
    ),
    _g(
      openCommandId(settingsCommandName),
      const ['الاعدادات', 'افتح الاعدادات'],
      const ['open settings', 'settings'],
    ),
    _g(
      SessionCommandIds.help,
      const ['مساعدة', 'الاوامر'],
      const ['help', 'list commands'],
    ),
    ...speechRateKeywordGroups,
    ...languageKeywordGroups,
    _g(
      SettingsCommandIds.textSizeCycle,
      const ['حجم الخط', 'كبر الخط'],
      const ['cycle text size', 'change text size'],
    ),
    ..._toggle(
      SettingsCommandIds.highContrastToggle,
      const ['التباين العالي'],
      const ['toggle high contrast'],
      const ['شغل التباين العالي'],
      const ['turn on high contrast'],
      const ['اقفل التباين العالي'],
      const ['turn off high contrast'],
    ),
    ..._toggle(
      SettingsCommandIds.hapticsToggle,
      const ['الاهتزاز'],
      const ['toggle haptics'],
      const ['شغل الاهتزاز'],
      const ['turn on haptics'],
      const ['اقفل الاهتزاز'],
      const ['turn off haptics'],
    ),
    ..._toggle(
      SettingsCommandIds.wakeWordToggle,
      const ['كلمة التنبيه'],
      const ['toggle wake word'],
      const ['شغل كلمة التنبيه'],
      const ['turn on wake word'],
      const ['اقفل كلمة التنبيه'],
      const ['turn off wake word'],
    ),
    ...cameraCommandKeywordGroups,
    ...ocrKeywordGroups,
    ...detectionKeywordGroups,
    ...visionKeywordGroups,
    ...guidanceKeywordGroups,
    ...sessionKeywordGroups,
  ];

  /// How a command is said in one language, for a question about it
  static String? phraseFor(CatalogEntry entry, CommandLocale locale) {
    bool same(KeywordGroup group) =>
        group.id == entry.id &&
        group.slots.entries.every((s) => entry.slots[s.key] == s.value);
    final groups = table.where(same).toList()
      ..sort((a, b) => b.slots.length.compareTo(a.slots.length));
    return groups.firstOrNull?.phrases[locale]?.firstOrNull;
  }

  static final List<String> allIds = table
      .map((g) => g.id)
      .toSet()
      .toList(growable: false);

  static final List<String> commandIds = allIds
      .where((id) => id != wakeId)
      .toList(growable: false);
}
