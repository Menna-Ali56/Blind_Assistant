enum QrScanStage {
  idle,
  opening,
  scanning,
  found,
  timedOut,
  failed;

  bool get isActive => this == opening || this == scanning;

  bool get canRestart => this == idle || this == timedOut || this == failed;
}
