/// Starts and stops the wake word listening that keeps the microphone while
/// the assistant is idle.
abstract interface class StandbyControl {
  /// False when this build has no wake word model
  bool get isAvailable;

  Future<void> start();

  Future<void> stop();
}

/// Used while the app ships without a wake word model
class NoStandbyControl implements StandbyControl {
  const NoStandbyControl();

  @override
  bool get isAvailable => false;

  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}
}
