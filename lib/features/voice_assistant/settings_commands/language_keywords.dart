import '../../../core/constants/app_languages.dart';
import '../domain/catalog/command_catalog.dart';
import '../domain/entities/command_locale.dart';
import 'settings_command_ids.dart';
import 'settings_command_slots.dart';

KeywordGroup _to(AppLanguage language, List<String> ar, List<String> en) =>
    KeywordGroup(
      id: SettingsCommandIds.languageSwitch,
      phrases: {CommandLocale.arEg: ar, CommandLocale.enUs: en},
      slots: {SettingsCommandSlots.language: language.name},
    );

/// Each language can be asked for in both languages
final List<KeywordGroup> languageKeywordGroups = [
  KeywordGroup(
    id: SettingsCommandIds.languageSwitch,
    phrases: const {
      CommandLocale.arEg: ['غير اللغة', 'تغيير اللغة'],
      CommandLocale.enUs: ['change language', 'switch language'],
    },
  ),
  _to(
    AppLanguage.english,
    const ['اتكلم انجليزي', 'اللغة الانجليزية'],
    const ['speak english', 'english'],
  ),
  _to(
    AppLanguage.arabic,
    const ['اتكلم عربي', 'اللغة العربية'],
    const ['speak arabic', 'arabic'],
  ),
];
