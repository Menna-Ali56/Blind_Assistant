/// Repeats one step until it is stopped or fails too many times in a row
///
/// Starting again ends the older run, so a quick stop and start never leaves
/// two loops reading the camera
class DetectionLoop {
  DetectionLoop({required this.maxFailures, required this.pause});

  final int maxFailures;
  final Duration pause;
  int _run = 0;

  Future<void> run({
    required bool Function() isActive,
    required Future<void> Function() step,
    required void Function(Object error, StackTrace stackTrace) onFail,
  }) async {
    final run = ++_run;
    bool current() => run == _run && isActive();
    var failures = 0;
    while (current()) {
      try {
        await step();
        failures = 0;
      } catch (error, stackTrace) {
        if (current() && ++failures >= maxFailures) onFail(error, stackTrace);
      }
      if (current()) await Future<void>.delayed(pause);
    }
  }
}
