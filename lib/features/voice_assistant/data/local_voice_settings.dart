import '../../../core/execution/feature_switches.dart';

/// Settings for local offline voice command processing
abstract final class LocalVoiceSettings {
  static const bool useCloudVoice = FeatureSwitches.openVoiceQuestions;

  static const double minSpeechDuration = 0.1;
  static const double minSilenceDuration = 0.1;

  static const String intentModelAsset = 'assets/voice_intents/model.json';

  static const double exactScore = 1.0;
  static const double containsScore = 0.9;
  static const double executeThreshold = 0.85;
  static const double confirmThreshold = 0.5;

  static const Duration vadWait = Duration(seconds: 3);
  static const Duration decodeTimeout = Duration(seconds: 15);

  static const String logContext = 'local_voice';
  static const String modelsMissingCode = 'local_voice_models_missing';
  static const String modelsMissingMessage = 'Local voice models missing';

  static const Set<String> confirmWords = {
    'نعم',
    'ايوه',
    'ايوا',
    'اه',
    'موافق',
    'اكيد',
    'yes',
    'yeah',
    'ok',
    'confirm',
  };

  static const Set<String> cancelWords = {
    'لا',
    'الغاء',
    'الغي',
    'لغي',
    'no',
    'cancel',
    'stop',
  };
}
