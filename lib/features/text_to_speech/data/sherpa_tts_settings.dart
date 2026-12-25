/// Config constants for offline Piper Arabic TTS
abstract final class SherpaTtsSettings {
  static const String modelFolder = 'models/vits-piper-ar_JO-kareem-medium';
  static const String modelFile = 'ar_JO-kareem-medium.onnx';
  static const String modelSha256 =
      'e8cf4ac98d47831f8a8150b90d25938b74bb6168cd03f431a8d43aa8bc8d8309';
  static const String tokensFile = 'tokens.txt';
  static const String dataDirName = 'espeak-ng-data';

  static const int numThreads = 2;
  static const int speakerId = 0;
  static const double defaultSpeed = 1.0;

  static const double minSample = -1.0;
  static const double maxSample = 1.0;
  static const int pcmMax = 32767;
  static const int msPerSecond = 1000;

  static const String wavMime = 'audio/wav';

  /// Counted from the start of the sound, only for a player that never says
  /// that it is done
  static const Duration completionGrace = Duration(milliseconds: 800);

  /// A busy phone needs time, giving up early would change the voice
  static const Duration synthesizeTimeout = Duration(seconds: 20);

  /// The first launch also copies the voice out of the app
  static const Duration loadLimit = Duration(seconds: 30);

  /// The clips come out of the app in a moment, a warning never waits longer
  static const Duration readyWordLimit = Duration(milliseconds: 200);
  static const Duration stopLimit = Duration(milliseconds: 300);

  /// A longer sentence is made in pieces so the first words come soon
  static const int longSentence = 70;

  static const String logContext = 'sherpa_tts';
  static const String missingFilesCode = 'sherpa_tts_missing_files';
  static const String initFailedCode = 'sherpa_tts_init_failed';
  static const String synthFailedCode = 'sherpa_tts_synth_failed';
  static const String gaveUpCode = 'sherpa_tts_gave_up';
  static const String gaveUpMessage =
      'Kareem failed twice, the phone voice speaks Arabic until a restart';
  static const String missingFilesMessage = 'Sherpa TTS model files missing';
  static const String initFailedMessage = 'Sherpa TTS init failed';
  static const String synthFailedMessage = 'Sherpa TTS generation failed';
}
