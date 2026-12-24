import 'package:baseer/core/output/output.dart';
import 'package:flutter_test/flutter_test.dart';

import 'timed_output_fakes.dart';

const Duration _step = Duration(milliseconds: 100);

void main() {
  late TimedChannel channel;
  late OutputCoordinator output;

  void build(WidgetTester tester) {
    DateTime now() => tester.binding.clock.now();
    channel = TimedChannel(now);
    output = OutputCoordinator(channel, now: now);
    addTearDown(output.dispose);
  }

  OutputMessage msg(String text, OutputPriority priority) =>
      OutputMessage(text: text, languageCode: 'ar', priority: priority);

  Future<void> run(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds * 10; i++) {
      await tester.pump(_step);
    }
  }

  testWidgets('danger cuts an answer and an answer cuts information', (
    tester,
  ) async {
    build(tester);
    output.submit(msg('info', OutputPriority.normal));
    await tester.pump(_step);
    output.submit(msg('reply', OutputPriority.reply));
    await tester.pump(_step);
    output.submit(msg('caution', OutputPriority.high));
    await tester.pump(_step);
    output.submit(msg('danger', OutputPriority.critical));
    await tester.pump(_step);
    expect(channel.texts, ['info', 'reply', 'caution', 'danger']);
    await run(tester, 30);
  });

  testWidgets('information waits for the end of an answer', (tester) async {
    build(tester);
    output.submit(msg('reply', OutputPriority.reply));
    await tester.pump(_step);
    output.submit(msg('info', OutputPriority.normal));
    await tester.pump(_step);
    expect(channel.texts, ['reply']);
    expect(channel.stops, 0);
    await run(tester, 12);
    expect(channel.texts, ['reply', 'info']);
    expect(channel.startOf('info').isBefore(channel.endOf('reply')), isFalse);
  });

  testWidgets('information that waited too long is not told', (tester) async {
    build(tester);
    for (final text in ['one', 'two']) {
      output.submit(msg(text, OutputPriority.reply));
    }
    output.submit(msg('old info', OutputPriority.normal));
    await run(tester, 25);
    expect(channel.texts, ['one', 'two']);
  });

  testWidgets('a newer answer of the same topic takes the place at once', (
    tester,
  ) async {
    build(tester);
    for (final text in ['fast', 'slow']) {
      output.submit(
        OutputMessage(
          text: text,
          languageCode: 'ar',
          priority: OutputPriority.reply,
          key: 'speed',
        ),
      );
      await tester.pump(_step);
    }
    expect(channel.texts, ['fast', 'slow']);
    expect(channel.stops, 1);
    await run(tester, 10);
  });
}
