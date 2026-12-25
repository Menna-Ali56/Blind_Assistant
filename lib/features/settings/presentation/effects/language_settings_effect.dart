import '../../../../core/localization/current_language.dart';
import '../../domain/entities/app_settings.dart';
import 'settings_effect.dart';

class LanguageSettingsEffect implements SettingsEffect {
  const LanguageSettingsEffect();

  @override
  void apply(AppSettings settings) => currentLanguage.value = settings.language;
}
