import '../../../../core/accessibility/screen_reader_status.dart';
import '../../../../core/output/output.dart';
import '../../domain/entities/app_settings.dart';
import '../settings_strings.dart';

/// Says a changed setting so a user who can not see hears the result
class SettingsVoice {
  const SettingsVoice({
    this._output,
    this._screenReader,
    this._languageCode = defaultLanguageCode,
  });

  static const String _speechKey = 'settings_changed';
  static const String _owner = 'settings';

  final OutputCoordinator? _output;
  final ScreenReaderStatus? _screenReader;
  final String Function() _languageCode;

  void voiceRate(AppSettings settings) => _changed(
    (strings) => strings.voiceRate,
    (strings) => strings.voiceRateValue(settings.voiceRate),
  );

  void language(AppSettings settings) => _changed(
    (strings) => strings.language,
    (strings) => strings.languageValue(settings.language),
  );

  void _changed(
    String Function(SettingsStrings strings) label,
    String Function(SettingsStrings strings) value,
  ) {
    // the screen reader reads the changed row by itself
    if (_screenReader?.isActive ?? false) return;
    final strings = SettingsStrings.of(_languageCode());
    _output?.submit(
      OutputMessage(
        text: strings.rowLabel(label(strings), value(strings)),
        languageCode: _languageCode(),
        key: _speechKey,
        ownerId: _owner,
        priority: OutputPriority.reply,
      ),
    );
  }
}
