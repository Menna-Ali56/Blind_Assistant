import 'dart:async';

import 'package:baseer/core/errors/failures/execution_failure.dart';
import 'package:baseer/core/errors/failures/network_failure.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:flutter_test/flutter_test.dart';

import 'currency_flow_harness.dart';

const _local = {ExecutionFeature.currency};

void main() {
  test('cloud lane: a clear note is shown and spoken', () async {
    final h = CurrencyFlowHarness(photos: [photo], reads: [note(50, 0.95)]);

    await h.run();

    expect(h.recognizer.lanes, [ExecutionLane.cloud]);
    expect(h.presenter.shown.single.denomination, 50);
    expect(h.said('50 Egyptian pounds'), isTrue);
    expect(h.flow.isRunning, isFalse);
  });

  test('local model answers alone when it is confident', () async {
    final h = CurrencyFlowHarness(
      photos: [photo],
      reads: [note(100, 0.9)],
      localModels: _local,
    );

    await h.run();

    expect(h.recognizer.lanes, [ExecutionLane.local]);
    expect(h.said('100 Egyptian pounds'), isTrue);
  });

  test('a weak local answer falls back to the cloud', () async {
    final h = CurrencyFlowHarness(
      photos: [photo],
      reads: [note(20, 0.3), note(200, 0.9)],
      localModels: _local,
    );

    await h.run();

    expect(h.recognizer.lanes, [ExecutionLane.local, ExecutionLane.cloud]);
    expect(h.presenter.shown.single.denomination, 200);
  });

  test('a failing local model falls back to the cloud', () async {
    final h = CurrencyFlowHarness(
      photos: [photo],
      reads: [StateError('model crashed'), note(10, 0.9)],
      localModels: _local,
    );

    await h.run();

    expect(h.recognizer.lanes, [ExecutionLane.local, ExecutionLane.cloud]);
    expect(h.presenter.shown.single.denomination, 10);
    expect(h.failures, isEmpty);
  });

  test(
    'weak answer offline asks for a retake and reopens the camera',
    () async {
      final h = CurrencyFlowHarness(
        photos: [photo, photo],
        reads: [note(20, 0.3), note(20, 0.9)],
        localModels: _local,
        online: false,
      );

      await h.run();

      expect(h.source.captures, 2);
      expect(h.said('not sure'), isTrue);
      expect(h.presenter.shown.single.denomination, 20);
    },
  );

  test('gives up after the maximum number of attempts', () async {
    final h = CurrencyFlowHarness(
      photos: [photo, photo],
      reads: [note(5, 0.2), note(5, 0.2)],
      maxAttempts: 2,
    );

    await h.run();

    expect(h.source.captures, 2);
    expect(h.presenter.shown, isEmpty);
    expect(h.said('not sure'), isTrue);
    expect(h.channel.spoken.last, contains('could not tell'));
  });

  test(
    'a weak note asks to flatten it when the server is unavailable',
    () async {
      final h = CurrencyFlowHarness(
        photos: [photo, photo],
        reads: [note(20, 0.3), const NetworkFailure(), note(20, 0.9)],
        localModels: _local,
      );

      await h.run();

      expect(h.failures, isEmpty);
      expect(h.said('Flatten the note'), isTrue);
      expect(h.presenter.shown.single.denomination, 20);
    },
  );

  test('scan another note starts a new round', () async {
    final h = CurrencyFlowHarness(
      photos: [photo, photo],
      reads: [note(50, 0.9), note(100, 0.9)],
      scanAgain: [true, false],
    );

    await h.run();

    expect(h.presenter.shown.map((r) => r.denomination), [50, 100]);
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
    final h = CurrencyFlowHarness(photos: [photo], reads: [note(50, 0.9)]);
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
    final h = CurrencyFlowHarness(photos: [photo], reads: [note(50, 0.9)]);
    h.recognizer.hold = Completer<void>();

    final first = h.flow.start();
    await h.pumpEvents();
    await h.flow.start();
    h.recognizer.hold!.complete();
    await first;

    expect(h.source.captures, 1);
  });
}
