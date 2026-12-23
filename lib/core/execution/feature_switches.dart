/// Features that are built here and wait for a service of another team
///
/// Each one is off until its service answers as docs/waiting_services.md
/// says. Turning one on needs a build setting and no code change.
abstract final class FeatureSwitches {
  static const bool photoQuestions = bool.fromEnvironment('PHOTO_QUESTIONS');

  static const bool walkingRoutes = bool.fromEnvironment('WALKING_ROUTES');

  static const bool openVoiceQuestions = bool.fromEnvironment(
    'OPEN_VOICE_QUESTIONS',
  );
}
