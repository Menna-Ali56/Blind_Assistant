import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'fakes_flow.dart';
import 'ocr_flow_harness.dart';

void main() {
  test('the flow stops after the maximum number of attempts', () async {
    final h = OcrFlowHarness(
      photos: [photo, photo, photo],
      metrics: [blurry, blurry, blurry],
      reads: [readableDocument, readableDocument],
      maxAttempts: 2,
    );

    await h.flow.start();

    expect(h.source.captures, 2);
    expect(h.flow.isRunning, isFalse);
  });

  test('a result that arrives after cancel is discarded', () async {
    final h = OcrFlowHarness(
      photos: [photo],
      metrics: [sharp],
      reads: [readableDocument],
    );

    final hold = Completer<void>();
    h.recognizer.hold = hold;

    final running = h.flow.start();

    await pumpEventQueue();

    expect(h.flow.isRunning, isTrue);

    h.flow.cancel();
    hold.complete();

    await running;

    expect(h.reading.calls, ['cancel']);
  });

  test('a second start while running is ignored', () async {
    final h = OcrFlowHarness(
      photos: [photo],
      metrics: [sharp],
      reads: [readableDocument],
    );

    final hold = Completer<void>();
    h.recognizer.hold = hold;

    final running = h.flow.start();

    await pumpEventQueue();
    await h.flow.start();

    hold.complete();

    await running;

    expect(h.source.captures, 1);
  });
}
