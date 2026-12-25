import '../domain/catalog/command_catalog.dart';
import '../domain/entities/command_locale.dart';
import 'settings_command_ids.dart';
import 'settings_command_slots.dart';

/// Said word for word these change the speed without a yes or no question
final List<KeywordGroup> speechRateKeywordGroups = [
  KeywordGroup(
    id: SettingsCommandIds.voiceRateCycle,
    phrases: const {
      CommandLocale.arEg: ['سرعة الصوت', 'غير سرعة الكلام'],
      CommandLocale.enUs: ['change voice speed', 'change voice rate'],
    },
  ),
  KeywordGroup(
    id: SettingsCommandIds.voiceRateCycle,
    phrases: const {
      CommandLocale.arEg: [
        'اسرع',
        'اتكلم اسرع',
        'اتكلم بسرعة',
        'سرع الكلام',
        'اسرع الكلام',
      ],
      CommandLocale.enUs: ['speak faster', 'faster', 'talk faster'],
    },
    slots: const {SettingsCommandSlots.direction: SettingsCommandSlots.faster},
  ),
  KeywordGroup(
    id: SettingsCommandIds.voiceRateCycle,
    phrases: const {
      CommandLocale.arEg: [
        'ابطا',
        'اتكلم ابطا',
        'اتكلم براحة',
        'بطا الكلام',
        'ابطا الكلام',
      ],
      CommandLocale.enUs: [
        'speak slower',
        'slower',
        'talk slower',
        'slow down',
      ],
    },
    slots: const {SettingsCommandSlots.direction: SettingsCommandSlots.slower},
  ),
];
