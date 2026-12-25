abstract interface class ConnectivityMonitor {
  bool get isOnline;

  /// True on a network that costs nothing for big files
  bool get isUnmetered;

  Stream<bool> get changes;

  Future<void> start();

  Future<void> stop();
}
