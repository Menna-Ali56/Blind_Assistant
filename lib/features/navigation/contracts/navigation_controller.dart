enum NavigationStatus {
  /// No navigation screen is open
  unavailable,
  idle,
  loading,
  selecting,
  awaitingStart,
  guiding,
  arrived,
  failed,
}

/// What the voice assistant may ask of the open navigation screen
abstract interface class NavigationController {
  NavigationStatus get status;

  void start();

  void next();

  void previous();

  void repeat();

  /// Opens the QR scanner to set the start point
  void scan();

  /// Picks a destination by its place in the spoken list, starting at 1
  /// Returns false when there is no such destination
  bool pickDestination(int number);

  void changeDestination();

  void retry();

  void cancel();
}
