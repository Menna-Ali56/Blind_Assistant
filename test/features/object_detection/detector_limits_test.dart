import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/safety/safety.dart';
import 'package:baseer/features/camera/data/camera_defaults.dart';
import 'package:baseer/features/object_detection/data/litert/lite_settings.dart';
import 'package:baseer/features/object_detection/domain/entities/detector_limits.dart';
import 'package:baseer/features/object_detection/object_detection.dart';
import 'package:baseer/features/object_detection/presentation/cubit/detection_watch.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each detector has the limit that fits its own speed', () async {
    var clock = DateTime(2026);
    final supervisor = ErrorSupervisor();
    final watchdog = SafetyWatchdog(supervisor: supervisor, now: () => clock);
    var stalls = 0;
    final watch = DetectionWatch(watchdog, onStall: () => stalls++);

    void after(DetectorLimits limits, Duration silence) {
      watch
        ..start(limits)
        ..beat();
      clock = clock.add(silence);
      watchdog.check();
    }

    const silence = Duration(seconds: 7);
    after(DetectorSettings.limits, silence);
    expect(stalls, 0);
    after(LiteSettings.limits, silence);
    expect(stalls, 1);
    watch.stop();
    await watchdog.stop();
    await supervisor.dispose();
  });

  test('one camera timeout and a slow result do not stop the warnings', () {
    // the slowest result measured on the test phone
    const slowest = Duration(milliseconds: 2166);
    final wait = CameraDefaults.frameTimeout + DetectorSettings.pause + slowest;
    expect(LiteSettings.limits.stall, greaterThan(wait));
  });
}
