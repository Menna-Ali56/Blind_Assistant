enum DetectionStatus {
  /// No detection screen is open
  unavailable,
  starting,
  running,
  paused,

  /// Stopped, failed or the model is missing, so it can be started again
  stopped,
}

/// What the voice assistant may ask of the open detection screen
abstract interface class DetectionController {
  DetectionStatus get status;

  void restart();

  void pause();

  void resume();

  /// Says what was seen last once more
  void repeat();

  void stop();
}
