import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/safety/safety.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class SpyGuard implements OutsideGuard {
  final List<String> calls = [];

  @override
  void start({required Duration first, required Duration next}) =>
      calls.add('start ${first.inSeconds} ${next.inSeconds}');

  @override
  void beat() => calls.add('beat');

  @override
  void suspend() => calls.add('suspend');

  @override
  void stop() => calls.add('stop');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const limit = Duration(seconds: 5);
  const first = Duration(seconds: 8);

  test('the outside guard follows the watch from start to release', () async {
    final guard = SpyGuard();
    final supervisor = ErrorSupervisor();
    final watchdog = SafetyWatchdog(supervisor: supervisor, outside: guard);
    watchdog.watch('way', timeout: limit, firstTimeout: first)
      ..beat()
      ..suspend()
      ..resume()
      ..release()
      ..beat();
    expect(guard.calls, ['start 8 5', 'beat', 'suspend', 'beat', 'stop']);
    await watchdog.stop();
    await supervisor.dispose();
  });

  test('a silence that the app told itself is not told twice', () async {
    var now = DateTime(2026);
    final guard = SpyGuard();
    final supervisor = ErrorSupervisor();
    final watchdog = SafetyWatchdog(
      supervisor: supervisor,
      now: () => now,
      outside: guard,
    )..watch('way', timeout: limit);
    now = now.add(limit * 2);
    watchdog.check();
    expect(guard.calls, ['start 5 5', 'suspend']);
    await watchdog.stop();
    expect(guard.calls.last, 'stop');
    await supervisor.dispose();
  });

  test('the phone gets the limits with extra time and the words', () async {
    const channel = MethodChannel(PlatformOutsideGuard.channelName);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      throw PlatformException(code: 'no');
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    PlatformOutsideGuard(message: () => 'stopped', languageCode: () => 'en')
      ..start(first: first, next: limit)
      ..beat()
      ..suspend()
      ..stop();
    await pumpEventQueue();
    final grace = PlatformOutsideGuard.grace.inMilliseconds;
    expect(calls.first.arguments, {
      PlatformOutsideGuard.firstArg: first.inMilliseconds + grace,
      PlatformOutsideGuard.limitArg: limit.inMilliseconds + grace,
      PlatformOutsideGuard.textArg: 'stopped',
      PlatformOutsideGuard.languageArg: 'en',
    });
    expect(calls.map((call) => call.method), [
      PlatformOutsideGuard.startMethod,
      PlatformOutsideGuard.beatMethod,
      PlatformOutsideGuard.suspendMethod,
      PlatformOutsideGuard.stopMethod,
    ]);
  });
}
