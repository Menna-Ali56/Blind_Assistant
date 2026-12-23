import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/safety/safety.dart';
import 'package:baseer/features/object_detection/object_detection.dart';
import 'package:baseer/features/object_detection/presentation/cubit/detection_watch.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'control_test_support.dart';

class FakeScreen implements ScreenAwake {
  final List<bool> asked = [];

  @override
  Future<void> keepOn({required bool on}) async => asked.add(on);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const second = Duration(seconds: 1);

  test('the first result may take longer and later ones may not', () async {
    var clock = DateTime(2026);
    final supervisor = ErrorSupervisor();
    final watchdog = SafetyWatchdog(supervisor: supervisor, now: () => clock);
    var stalls = 0;
    final watch = DetectionWatch(watchdog, onStall: () => stalls++)
      ..start(DetectorSettings.limits);

    clock = clock.add(DetectorSettings.firstResultTimeout);
    watchdog.check();
    expect(stalls, 0);
    watch.beat();
    clock = clock.add(DetectorSettings.stallTimeout + second);
    watchdog.check();
    expect(stalls, 1);
    watch.stop();
    await watchdog.stop();
    await supervisor.dispose();
  });

  test('the screen stays on only while detection runs', () async {
    final screen = FakeScreen();
    final harness = ControlHarness(screen: screen);
    addTearDown(harness.cubit.close);
    harness.detector.onDetect = (_) {
      expect(screen.asked, [true]);
      harness.cubit.pause();
      expect(screen.asked, [true, false]);
      harness.cubit.resume();
      harness.cubit.stop();
    };
    await harness.cubit.start();
    expect(harness.cubit.state.stage, DetectionStage.stopped);
    expect(screen.asked, [true, false, true, false]);
  });

  test('the phone gets the request and a refusal is not an error', () async {
    const channel = MethodChannel(PlatformScreenAwake.channelName);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <Object?>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add((call.method, call.arguments));
      if (call.arguments == false) throw PlatformException(code: 'no');
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await const PlatformScreenAwake().keepOn(on: true);
    await const PlatformScreenAwake().keepOn(on: false);
    expect(calls, [
      (PlatformScreenAwake.keepOnMethod, true),
      (PlatformScreenAwake.keepOnMethod, false),
    ]);
  });
}
