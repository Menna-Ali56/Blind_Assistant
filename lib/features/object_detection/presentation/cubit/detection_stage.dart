enum DetectionStage {
  idle,
  loading,
  running,
  modelMissing,
  failed,
  stopped;

  bool get isActive => this == loading || this == running;

  bool get canRestart =>
      this == modelMissing || this == failed || this == stopped;
}
