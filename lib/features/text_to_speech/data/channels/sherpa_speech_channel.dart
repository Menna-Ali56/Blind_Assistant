import '../../../../core/constants/app_languages.dart';
import '../../../../core/errors/errors.dart';
import '../../../../core/output/output.dart';
import '../../../../core/spoken_text/spoken_text.dart';
import '../audio_wave_player.dart';
import '../data_sources/sherpa_tts_data_source.dart';
import '../kareem_voice.dart';
import '../ready_words.dart';
import '../sherpa_tts_settings.dart';
import '../speech_sentences.dart';

typedef SpeechSpeedLookup = double Function();

/// The only way out for speech. Kareem speaks all Arabic
///
/// The voice of the phone speaks English. It speaks Arabic only after Kareem
/// failed twice in a row, and then until the app is closed, so the two voices
/// never take turns
class SherpaSpeechChannel implements SpeechChannel, SpeechPreparer {
  SherpaSpeechChannel({
    required SherpaTtsDataSource sherpa,
    required this._player,
    required this._fallback,
    this._words,
    this._speed = _defaultSpeed,
    ErrorLogger logger = const ErrorLogger(),
  }) : _kareem = KareemVoice(sherpa, logger);

  static double _defaultSpeed() => SherpaTtsSettings.defaultSpeed;

  final KareemVoice _kareem;
  final WaveAudioPlayer _player;
  final SpeechChannel _fallback;
  final SpeechSpeedLookup _speed;
  final ReadyWords? _words;

  int _turn = 0;
  bool _mayHaveSound = false;

  bool get isUsingFallback => _kareem.hasFailed;

  @override
  Future<void> speak(
    String text, {
    required String languageCode,
    required OutputPriority priority,
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    final turn = ++_turn;
    if (_mayHaveSound) await _silence();
    if (turn != _turn) return;
    _mayHaveSound = true;
    final left = _isArabic(languageCode)
        ? await _sayArabic(clean, turn, isUrgent: priority.isUrgent)
        : clean;
    if (left != null && turn == _turn) {
      await _fallback.speak(
        left,
        languageCode: languageCode,
        priority: priority,
      );
    }
    if (turn == _turn) _mayHaveSound = false;
  }

  /// Gives the words that Kareem could not say, null when nothing is left
  ///
  /// Danger never waits for the engine. A sentence that is not made yet is
  /// heard as its first word only, from a clip inside the app
  Future<String?> _sayArabic(
    String text,
    int turn, {
    required bool isUrgent,
  }) async {
    final ready = _kareem.ready(spokenArabicOf(text), _speed());
    if (ready != null) {
      await _player.play(ready.wav, duration: ready.duration);
      return null;
    }
    if (!isUrgent) return _sayAll(text, turn);
    final word = await _words?.find(text, _speed());
    if (turn != _turn) return null;
    if (word == null) return _sayAll(text, turn);
    await _player.play(word.audio.wav, duration: word.audio.duration);
    if (turn != _turn) return null;
    if (word.isOwn) return _kareem.hasFailed ? word.rest : null;
    return _sayAll(text, turn);
  }

  Future<String?> _sayAll(String text, int turn) async {
    final parts = speechSentencesOf(text);
    _Made? next;
    for (var i = 0; i < parts.length; i++) {
      var made = next ?? _make(parts[i]);
      // a new speed counts from the next sentence
      if (made.speed != _speed()) made = _make(parts[i]);
      final audio = await made.audio;
      if (turn != _turn) return null;
      if (audio == null) return parts.skip(i).join(' ');
      // made while this one plays
      next = i + 1 < parts.length ? _make(parts[i + 1]) : null;
      await _player.play(audio.wav, duration: audio.duration);
      if (turn != _turn) return null;
    }
    return null;
  }

  _Made _make(String part) {
    final speed = _speed();
    return (speed: speed, audio: _kareem.make(spokenArabicOf(part), speed));
  }

  @override
  Future<void> prepare(
    List<String> texts, {
    required String languageCode,
  }) async {
    if (!_isArabic(languageCode)) return;
    await _words?.load();
    await _kareem.prepare([
      for (final text in texts) spokenArabicOf(text),
    ], _speed);
  }

  @override
  Future<void> stop() async {
    _turn++;
    await _silence();
  }

  /// A phone that does not answer must not hold back a warning
  Future<void> _silence() => Future.wait([
    _player.stop(),
    _fallback.stop(),
  ]).timeout(SherpaTtsSettings.stopLimit, onTimeout: () => const []);

  @override
  Future<void> haptic(OutputHaptic kind) => _fallback.haptic(kind);

  bool _isArabic(String languageCode) =>
      languageCode.toLowerCase().startsWith(AppLanguages.arabic);
}

typedef _Made = ({double speed, Future<SherpaSynthesizedAudio?> audio});
