import 'package:baseer/core/errors/failures/network_failure.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:flutter_test/flutter_test.dart';

import 'currency_flow_harness.dart';

const _local = {ExecutionFeature.currency};

void main() {
  test('cloud lane: a clear note is shown and spoken', () async {
    final h = CurrencyFlowHarness(
      photos: [photo],
      reads: threeOf(note(50, 0.95)),
    );

    await h.run();

    expect(h.recognizer.lanes, threeOf(ExecutionLane.cloud));
    expect(h.presenter.shown.single.denomination, 50);
    expect(h.said('50 Egyptian pounds'), isTrue);
    expect(h.flow.isRunning, isFalse);
  });

  test('local model answers alone when it is confident', () async {
    final h = CurrencyFlowHarness(
      photos: [photo],
      reads: threeOf(note(100, 0.9)),
      localModels: _local,
    );

    await h.run();

    expect(h.recognizer.lanes, threeOf(ExecutionLane.local));
    expect(h.said('100 Egyptian pounds'), isTrue);
  });

  test('a weak local answer falls back to the cloud', () async {
    final h = CurrencyFlowHarness(
      photos: [photo],
      reads: [
        for (final _ in photo.frames) ...[note(20, 0.3), note(200, 0.9)],
      ],
      localModels: _local,
    );

    await h.run();

    expect(h.recognizer.lanes, [
      for (final _ in photo.frames) ...[
        ExecutionLane.local,
        ExecutionLane.cloud,
      ],
    ]);
    expect(h.presenter.shown.single.denomination, 200);
  });

  test('a failing local model falls back to the cloud', () async {
    final h = CurrencyFlowHarness(
      photos: [photo],
      reads: [
        for (final _ in photo.frames) ...[
          StateError('model crashed'),
          note(10, 0.9),
        ],
      ],
      localModels: _local,
    );

    await h.run();

    expect(h.recognizer.lanes, [
      for (final _ in photo.frames) ...[
        ExecutionLane.local,
        ExecutionLane.cloud,
      ],
    ]);
    expect(h.presenter.shown.single.denomination, 10);
    expect(h.failures, isEmpty);
  });

  test(
    'weak answer offline asks for a retake and reopens the camera',
    () async {
      final h = CurrencyFlowHarness(
        photos: [photo, photo],
        reads: [note(20, 0.3), ...threeOf(note(20, 0.9))],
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
        reads: [
          note(20, 0.3),
          const NetworkFailure(),
          ...threeOf(note(20, 0.9)),
        ],
        localModels: _local,
      );

      await h.run();

      expect(h.failures, isEmpty);
      expect(h.said('Flatten the note'), isTrue);
      expect(h.presenter.shown.single.denomination, 20);
    },
  );
}
