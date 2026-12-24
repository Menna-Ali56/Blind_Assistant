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

  bool isReady(String text, double speed) =>
      !_failed && _source.isPrepared(text, speed: speed);

  /// Null when Kareem can not speak at all
  Future<SherpaSynthesizedAudio?> make(String text, double speed) =>
      _twice(() => _source.synthesize(text, speed: speed));

  /// False when there is no use in preparing more
  Future<bool> prepare(String text, double speed) async {
    if (_failed) return false;
    try {
      await _source.prepare(text, speed: speed);
      return true;
    } on SpeechException {
      // speaking reports it
      return false;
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
