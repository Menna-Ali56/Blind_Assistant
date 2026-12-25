import 'dart:async';

import 'package:baseer/core/errors/failures/execution_failure.dart';
import 'package:baseer/core/errors/failures/network_failure.dart';
import 'package:baseer/features/currency/flow/texts/currency_flow_texts_en.dart';
import 'package:flutter_test/flutter_test.dart';

import 'currency_flow_harness.dart';

void main() {
  test('scan another note starts a new round', () async {
    final h = CurrencyFlowHarness(
      photos: [photo, photo],
      reads: [...threeOf(note(50, 0.9)), ...threeOf(note(100, 0.9))],
      scanAgain: [true, false],
    );

    await h.run();

    expect(h.presenter.shown.map((r) => r.denomination), [50, 100]);
    // the user is told once that this is only an estimate
    final estimate = englishCurrencyFlowTexts.estimateNote;
    final told = h.channel.spoken.where((text) => text.contains(estimate));
    expect(told, ['50 Egyptian pounds. $estimate']);
    expect(h.channel.spoken, contains('100 Egyptian pounds'));
  });

  test('leaving the camera ends the flow silently', () async {
    final h = CurrencyFlowHarness(photos: [null]);

    await h.run();

    expect(h.recognizer.lanes, isEmpty);
    expect(h.failures, isEmpty);
    expect(h.channel.spoken, isEmpty);
  });

  test('offline without a local model never opens the camera', () async {
    final h = CurrencyFlowHarness(online: false);

    await h.run();

    expect(h.source.captures, 0);
    expect(h.failures.single, isA<ExecutionFailure>());
  });

  test('a cloud failure is reported and stops the flow', () async {
    final h = CurrencyFlowHarness(
      photos: [photo],
      reads: [const NetworkFailure()],
    );

    await h.run();

    expect(h.failures.single, isA<NetworkFailure>());
    expect(h.presenter.shown, isEmpty);
    expect(h.source.captures, 1);
  });

  test('cancel while recognizing says nothing and cancels the cloud', () async {
    final h = CurrencyFlowHarness(
      photos: [photo],
      reads: threeOf(note(50, 0.9)),
    );
    h.recognizer.hold = Completer<void>();

    final running = h.flow.start();
    await h.pumpEvents();
    expect(h.flow.isRunning, isTrue);
    h.flow.cancel();
    h.recognizer.hold!.complete();
    await running;
    await h.pumpEvents();

    expect(h.recognizer.cancels, 1);
    expect(h.presenter.shown, isEmpty);
    expect(h.said('50 Egyptian'), isFalse);
  });

  test('a second start while running is ignored', () async {
    final h = CurrencyFlowHarness(
      photos: [photo],
      reads: threeOf(note(50, 0.9)),
    );
    h.recognizer.hold = Completer<void>();

    final first = h.flow.start();
    await h.pumpEvents();
    await h.flow.start();
    h.recognizer.hold!.complete();
    await first;

    expect(h.source.captures, 1);
  });
}
