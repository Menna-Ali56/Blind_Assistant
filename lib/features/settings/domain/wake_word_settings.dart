abstract final class WakeWordSettings {
  /// Off until a wake word model is chosen and shipped with the app
  static const bool included = bool.fromEnvironment('WAKE_WORD');
}
