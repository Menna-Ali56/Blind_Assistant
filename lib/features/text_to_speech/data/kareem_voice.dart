import '../../../core/errors/errors.dart';
import 'data_sources/sherpa_tts_data_source.dart';
import 'sherpa_tts_settings.dart';

/// Makes speech with Kareem and decides when he has failed
///
/// One bad sentence starts him again. Only a second failure in a row ends his
/// turn, and it is written to the log
class KareemVoice {
  KareemVoice(this._source, this._logger);

  final SherpaTtsDataSource _source;
  final ErrorLogger _logger;
  bool _failed = false;

  bool get hasFailed => _failed;

  /// Audio made before still plays after the engine has failed
  SherpaSynthesizedAudio? ready(String text, double speed) =>
      _source.prepared(text, speed: speed);

  /// Null when Kareem can not speak at all
  Future<SherpaSynthesizedAudio?> make(String text, double speed) =>
      _twice(() => _source.synthesize(text, speed: speed));

  /// Saved audio comes first because it needs no engine. Making the rest ends
  /// at the first error, speaking reports it
  Future<void> prepare(List<String> texts, double Function() speed) async {
    final missing = <String>[];
    for (final text in texts) {
      if (!await _source.restore(text, speed: speed())) missing.add(text);
    }
    try {
      for (final text in missing) {
        await _source.prepare(text, speed: speed());
      }
    } on SpeechException {
      return;
    }
  }

  Future<SherpaSynthesizedAudio?> _twice(
    Future<SherpaSynthesizedAudio> Function() work,
  ) async {
    if (_failed) return null;
    try {
      return await _checked(work);
    } catch (error, stackTrace) {
      _log(error, stackTrace);
    }
    try {
      await _source.restart();
      return await _checked(work);
    } catch (error, stackTrace) {
      if (!_failed) {
        _log(
          SpeechException(
            message: SherpaTtsSettings.gaveUpMessage,
            code: SherpaTtsSettings.gaveUpCode,
            cause: error,
          ),
          stackTrace,
        );
      }
      _failed = true;
      return null;
    }
  }

  Future<SherpaSynthesizedAudio> _checked(
    Future<SherpaSynthesizedAudio> Function() work,
  ) async {
    final audio = await work();
    if (!audio.isEmpty) return audio;
    throw const SpeechException(
      message: SherpaTtsSettings.synthFailedMessage,
      code: SherpaTtsSettings.synthFailedCode,
    );
  }

  void _log(Object error, StackTrace stackTrace) =>
      _logger.log(error, stackTrace, context: SherpaTtsSettings.logContext);
}
