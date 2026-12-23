import 'dart:async';

import 'package:baseer/core/feedback/feedback_cue.dart';
import 'package:baseer/core/output/output.dart';
import 'package:flutter_test/flutter_test.dart';

import 'output_test_support.dart' show msg;
import 'timed_output_fakes.dart';

const _long = 'long sentence';
const _step = Duration(milliseconds: 10);
const _whole = Duration(seconds: 20);

void main() {
  late TimedChannel channel;
  late TimedCues cues;
  late OutputCoordinator output;

  void build(WidgetTester tester, {bool slow = false}) {
    DateTime now() => tester.binding.clock.now();
    channel = TimedChannel(now, slowStop: slow);
    cues = TimedCues(now, slow: slow);
    output = OutputCoordinator(
      channel,
      cues: cues,
      focus: TimedFocus(slow: slow),
      now: now,
    );
    addTearDown(output.dispose);
  }

  Future<void> run(WidgetTester tester, Duration time) async {
    for (var spent = Duration.zero; spent < time; spent += _step) {
      await tester.pump(_step);
    }
  }

  Future<DateTime> sayLong(WidgetTester tester) async {
    output.submit(msg(_long));
    await run(tester, const Duration(seconds: 2));
    expect(channel.texts, [_long]);
    return tester.binding.clock.now();
  }

  for (final slow in [false, true]) {
    final phone = slow ? 'slow' : 'normal';
    testWidgets('L1 cuts a long sentence in time on a $phone phone', (
      tester,
    ) async {
      build(tester, slow: slow);
      final sent = await sayLong(tester);

      output.submit(
        msg(
          'stop',
          priority: OutputPriority.critical,
          haptic: OutputHaptic.heavy,
        ),
      );
      await run(tester, OutputTiming.urgentStartTarget);

      expect(channel.stops, 1);
      expect(cues.startOf(FeedbackCue.warningEmergency), sent);
      expect(channel.haptics.single, sent);
      final delay = channel.startOf('stop').difference(sent);
      expect(delay, lessThanOrEqualTo(OutputTiming.urgentStartTarget));
      await run(tester, _whole);
    });
  }

  testWidgets('L1 does not wait for the tone of a routine message', (
    tester,
  ) async {
    build(tester, slow: true);
    output.submit(msg(_long));
    await run(tester, const Duration(milliseconds: 100));
    expect(channel.texts, isEmpty);
    final sent = tester.binding.clock.now();

    output.submit(msg('stop', priority: OutputPriority.critical));
    await run(tester, OutputTiming.urgentStartTarget);

    expect(channel.texts, ['stop']);
    final delay = channel.startOf('stop').difference(sent);
    expect(delay, lessThanOrEqualTo(OutputTiming.urgentStartTarget));
    await run(tester, _whole);
  });

  testWidgets('L2 cuts L3 and L4 but never L1', (tester) async {
    build(tester);
    final sent = await sayLong(tester);
    output.submit(msg('turn left', priority: OutputPriority.high));
    await run(tester, OutputTiming.urgentStartTarget);
    final delay = channel.startOf('turn left').difference(sent);
    expect(delay, lessThanOrEqualTo(OutputTiming.urgentStartTarget));

    output.submit(msg('stop', priority: OutputPriority.critical));
    await run(tester, OutputTiming.urgentStartTarget);
    output.submit(msg('turn right', priority: OutputPriority.high));
    await run(tester, OutputTiming.urgentStartTarget);
    expect(channel.texts, [_long, 'turn left', 'stop']);
    await run(tester, _whole);
    expect(channel.texts.last, 'turn right');
  });

  testWidgets('L3 waits for the sentence end even for the same topic', (
    tester,
  ) async {
    build(tester);
    output.submit(msg(_long, key: 'topic'));
    await run(tester, const Duration(seconds: 1));
    output.submit(msg('info', key: 'topic'));
    await run(tester, const Duration(seconds: 2));
    expect(channel.stops, 0);
    expect(channel.texts, [_long]);
    await run(tester, _whole);
    expect(channel.texts, [_long, 'info']);
  });

  testWidgets('L3 of the same topic never cuts or drops an L1', (tester) async {
    build(tester);
    output
      ..submit(msg('stop', key: 'road', priority: OutputPriority.critical))
      ..submit(msg('person left', key: 'road'));
    await run(tester, _whole);
    expect(channel.stops, 0);
    expect(channel.texts, ['stop', 'person left']);
  });

  testWidgets('L4 plays only after a short silence', (tester) async {
    build(tester);
    output
      ..submit(msg('ambient', priority: OutputPriority.low))
      ..submit(msg('line one'));
    unawaited(
      output.busyChanges
          .firstWhere((busy) => !busy)
          .then((_) => output.submit(msg('line two'))),
    );
    await run(tester, _whole);
    expect(channel.texts, ['line one', 'line two', 'ambient']);
    final gap = channel
        .startOf('ambient')
        .difference(channel.endOf('line two'));
    expect(gap, greaterThanOrEqualTo(OutputTiming.quietGap));
  });

  testWidgets('duplicates of spoken and waiting speech are dropped', (
    tester,
  ) async {
    build(tester);
    for (var i = 0; i < 3; i++) {
      output.submit(msg('stop', priority: OutputPriority.critical));
      output.submit(msg('info'));
      await run(tester, const Duration(milliseconds: 200));
    }
    await run(tester, _whole);
    expect(channel.stops, 0);
    expect(channel.texts, ['stop', 'info']);
  });

  testWidgets('a warning that is no longer true is discarded', (tester) async {
    build(tester);
    output
      ..submit(msg('stop', priority: OutputPriority.critical))
      ..submit(
        msg(
          'old turn',
          priority: OutputPriority.high,
          expiresAfter: const Duration(seconds: 1),
        ),
      );
    await run(tester, _whole);
    expect(channel.texts, ['stop']);
  });
}
