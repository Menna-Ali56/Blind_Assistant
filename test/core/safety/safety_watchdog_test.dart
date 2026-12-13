import 'dart:async';

import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/safety/safety.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const timeout = Duration(seconds: 5);
  late DateTime clock;
  late ErrorSupervisor supervisor;
  late SafetyWatchdog watchdog;
  late List<ErrorReport> reports;
  late StreamSubscription<ErrorReport> subscription;

  void advance(int seconds) => clock = clock.add(Duration(seconds: seconds));

  Future<void> check() async {
    watchdog.check();
    await pumpEventQueue();
  }

  setUp(() {
    clock = DateTime(2026);
    supervisor = ErrorSupervisor(now: () => clock);
    reports = [];
    subscription = supervisor.reports.listen(reports.add);
    watchdog = SafetyWatchdog(supervisor: supervisor, now: () => clock);
  });

  tearDown(() async {
    await subscription.cancel();
    await watchdog.stop();
    await supervisor.dispose();
  });

  test('a feature that keeps beating is never reported', () async {
    final handle = watchdog.watch('camera', timeout: timeout);

    advance(4);
    handle.beat();
    advance(4);
    handle.beat();
    advance(5);
    await check();

    expect(reports, isEmpty);
    expect(handle.isStalled, isFalse);
  });

  test('silence past the timeout is reported once with its name', () async {
    var stalls = 0;
    final handle = watchdog.watch(
      'camera',
      timeout: timeout,
      onStall: () => stalls++,
    );

    advance(6);
    await check();
    advance(6);
    await check();

    expect(reports, hasLength(1));
    expect(reports.single.failure, isA<StallFailure>());
    expect(reports.single.source, 'camera');
    expect(stalls, 1);
    expect(handle.isStalled, isTrue);
  });

  test('exactly the timeout is still fine', () async {
    watchdog.watch('camera', timeout: timeout);

    advance(5);
    await check();

    expect(reports, isEmpty);
  });

  test('a stall sends the app to the safe state', () async {
    watchdog.watch('camera', timeout: timeout);

    advance(6);
    await check();

    expect(const SafeStatePolicy().requiresSafeState(reports.single), isTrue);
  });

  test('a suspended feature is not watched until it resumes', () async {
    final handle = watchdog.watch('camera', timeout: timeout);

    handle.suspend();
    advance(60);
    await check();
    expect(reports, isEmpty);

    handle.resume();
    advance(4);
    await check();
    expect(reports, isEmpty);

    advance(2);
    await check();
    expect(reports, hasLength(1));
  });

  test('a beat after a stall means it recovered and can stall again', () async {
    final handle = watchdog.watch('camera', timeout: timeout);

    advance(6);
    await check();
    handle.beat();
    expect(handle.isStalled, isFalse);

    advance(6);
    await check();
    expect(reports, hasLength(2));
  });

  test('a released feature is forgotten', () async {
    final handle = watchdog.watch('camera', timeout: timeout);
    expect(watchdog.activeCount, 1);

    handle.release();
    handle.release();
    advance(60);
    await check();

    expect(watchdog.activeCount, 0);
    expect(reports, isEmpty);
  });

  test('features are watched separately', () async {
    final camera = watchdog.watch('camera', timeout: timeout);
    watchdog.watch('detector', timeout: const Duration(seconds: 2));

    advance(3);
    camera.beat();
    await check();

    expect(reports.map((r) => r.source), ['detector']);
  });

  test('a failing onStall never breaks the check', () async {
    watchdog.watch(
      'camera',
      timeout: timeout,
      onStall: () => throw StateError('boom'),
    );

    advance(6);
    await check();

    expect(reports, hasLength(1));
  });

  test('stop forgets everything', () async {
    watchdog.watch('camera', timeout: timeout);

    await watchdog.stop();
    advance(60);
    await check();

    expect(watchdog.activeCount, 0);
    expect(reports, isEmpty);
  });
}
