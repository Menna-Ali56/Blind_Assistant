/// How long a detector may take before the screen stops as stuck
class DetectorLimits {
  const DetectorLimits({required this.stall, required this.first});

  final Duration stall;

  /// The first result also waits for the camera to start
  final Duration first;
}
