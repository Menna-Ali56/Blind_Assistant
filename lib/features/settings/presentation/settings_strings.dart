import '../../../core/consent/consent_scope.dart';
import '../../../core/constants/app_languages.dart';
import '../domain/entities/app_settings.dart';
import 'cubit/text_size_step.dart';
import 'texts/settings_strings_ar.dart';
import 'texts/settings_strings_en.dart';

class SettingsStrings {
  SettingsStrings.of(String languageCode)
    : _t = languageCode.toLowerCase().startsWith(AppLanguages.arabic)
          ? arabicSettingsStrings
          : englishSettingsStrings;
  final Map<String, String> _t;
  String _s(String key) => _t[key]!;

  String get title => _s('title');
  String get eyebrow => _s('eyebrow');
  String get sectionAccessibility => _s('sectionAccessibility');
  String get sectionPreferences => _s('sectionPreferences');
  String get sectionPrivacy => _s('sectionPrivacy');
  String get loading => _s('loading');
  String get language => _s('language');
  String get voiceRate => _s('voiceRate');
  String get textSize => _s('textSize');
  String get highContrast => _s('highContrast');
  String get haptics => _s('haptics');
  String get wakeWord => _s('wakeWord');
  String get imageUpload => _s('imageUpload');
  String get audioUpload => _s('audioUpload');
  String get walkLocation => _s('walkLocation');
  String get logout => _s('logout');
  String get logoutValue => _s('logoutValue');
  String get logoutHint => _s('logoutHint');
  String get deleteData => _s('deleteData');
  String get deleteValue => _s('deleteValue');
  String get changeHint => _s('changeHint');
  String get deleteHint => _s('deleteHint');
  String get deleteTitle => _s('deleteTitle');
  String get deleteMessage => _s('deleteMessage');
  String get deleteConfirm => _s('deleteConfirm');
  String get deleteCancel => _s('deleteCancel');
  String get deletedTitle => _s('deletedTitle');
  String get deletedMessage => _s('deletedMessage');
  String get back => _s('back');
  String get goBack => _s('goBack');

  String consentLabel(ConsentScope scope) => switch (scope) {
    ConsentScope.imageUpload => imageUpload,
    ConsentScope.audioUpload => audioUpload,
    ConsentScope.walkLocation => walkLocation,
  };

  String languageValue(AppLanguage language) => _s('language_${language.name}');

  String voiceRateValue(VoiceRate rate) => _s('rate_${rate.name}');

  String textSizeValue(TextSizeStep step) => _s('size_${step.name}');

  String onOff(bool value) => _s(value ? 'on' : 'off');

  String allowed(bool value) => _s(value ? 'allowed' : 'notAllowed');

  /// What a screen reader says for a row.
  String rowLabel(String label, String value) =>
      '$label${_s('separator')}$value';
}
