import 'dart:async';

import 'package:baseer/core/errors/supervisors/error_supervisor.dart';
import 'package:baseer/features/ocr/contracts/ocr_document.dart';
import 'package:baseer/features/ocr/contracts/reading_status.dart';
import 'package:baseer/features/ocr/reading/line_reading_controller.dart';
import 'package:baseer/features/ocr/reading/line_speaker.dart';
import 'package:baseer/features/ocr/reading/texts/reading_texts_en.dart';
import 'package:flutter_test/flutter_test.dart';



class FakeSpeaker implements LineSpeaker {
  final List<String> spoken = [];
  int stops = 0;
  Completer<void>? _current;

  @override
  Future<void> speak(String text, {required String languageCode}) {
    spoken.add(text);
    final completer = Completer<void>();
    _current = completer;
    return completer.future;
  }

  @override
  Future<void> stop() async {
    stops++;
    finishLine();
  }

  void finishLine() {
    final current = _current;
    _current = null;
    if (current != null && !current.isCompleted) current.complete();
  }
}

OcrDocument documentOf(List<String> texts) => OcrDocument(
  blocks: [
    for (var i = 0; i < texts.length; i++)
      OcrBlock(
        text: texts[i],
        language: 'en',
        box: const OcrBox(left: 0, top: 0, width: 1, height: 1),
        order: i,
      ),
  ],
);

void main() {
  late FakeSpeaker speaker;
  late LineReadingController reading;

  setUp(() {
    speaker = FakeSpeaker();
    reading = LineReadingController(
      speaker: speaker,
      supervisor: ErrorSupervisor(),
      languageCode: () => 'en',
    );
  });

  tearDown(() => reading.dispose());

  Future<void> loadThree() => reading.load(documentOf(['one\ntwo', 'three']));

  test('a document without text leaves nothing to read', () async {
    await reading.load(const OcrDocument());
    expect(reading.status, ReadingStatus.empty);
  });

  test('a document with text is ready and silent', () async {
    await loadThree();
    expect(reading.status, ReadingStatus.ready);
    expect(speaker.spoken, isEmpty);
  });

  test('start returns at once and reads every line in order', () async {
    await loadThree();
    await reading.start();
    expect(reading.status, ReadingStatus.reading);
    await pumpEventQueue();
    expect(speaker.spoken, ['one']);

    speaker.finishLine();
    await pumpEventQueue();
    speaker.finishLine();
    await pumpEventQueue();
    expect(speaker.spoken, ['one', 'two', 'three']);

    speaker.finishLine();
    await pumpEventQueue();
    expect(reading.status, ReadingStatus.finished);
    expect(speaker.spoken.last, englishReadingTexts.finished);
  });

  test('pause cuts the line and resume reads it again', () async {
    await loadThree();
    await reading.start();
    await pumpEventQueue();

    await reading.pause();
    expect(reading.status, ReadingStatus.paused);
    await pumpEventQueue();
    expect(speaker.spoken, ['one']);

    await reading.resume();
    await pumpEventQueue();
    expect(reading.status, ReadingStatus.reading);
    expect(speaker.spoken, ['one', 'one']);
  });

  test('repeat reads the current line again', () async {
    await loadThree();
    await reading.start();
    await pumpEventQueue();

    await reading.repeat();
    await pumpEventQueue();
    expect(speaker.spoken, ['one', 'one']);
  });

  test('next line skips ahead and finishes after the last line', () async {
    await loadThree();
    await reading.start();
    await pumpEventQueue();

    await reading.nextLine();
    await pumpEventQueue();
    await reading.nextLine();
    await pumpEventQueue();
    expect(speaker.spoken, ['one', 'two', 'three']);

    await reading.nextLine();
    expect(reading.status, ReadingStatus.finished);
  });

  test('next line while paused reads the next line', () async {
    await loadThree();
    await reading.start();
    await pumpEventQueue();
    await reading.pause();

    await reading.nextLine();
    await pumpEventQueue();
    expect(reading.status, ReadingStatus.reading);
    expect(speaker.spoken, ['one', 'two']);
  });

  test('two quick next line commands never read at the same time', () async {
    await loadThree();
    await reading.start();
    await pumpEventQueue();

    await Future.wait([reading.nextLine(), reading.nextLine()]);
    await pumpEventQueue();
    expect(speaker.spoken, ['one', 'two']);

    speaker.finishLine();
    await pumpEventQueue();
    expect(speaker.spoken, ['one', 'two', 'three']);
  });

  test('repeat after the end reads the last line', () async {
    await reading.load(documentOf(['only']));
    await reading.start();
    await pumpEventQueue();
    speaker.finishLine();
    await pumpEventQueue();
    expect(reading.status, ReadingStatus.finished);

    await reading.repeat();
    await pumpEventQueue();
    expect(reading.status, ReadingStatus.reading);
    expect(speaker.spoken.last, 'only');
  });

  test('cancel clears the document and start has nothing to read', () async {
    await loadThree();
    await reading.start();
    await pumpEventQueue();

    await reading.cancel();
    expect(reading.status, ReadingStatus.empty);

    await reading.start();
    await pumpEventQueue();
    expect(speaker.spoken, ['one']);
  });

  test('statuses are published once per change', () async {
    final seen = <ReadingStatus>[];
    final sub = reading.statuses.listen(seen.add);
    await loadThree();
    await reading.start();
    await reading.pause();
    await pumpEventQueue();
    await sub.cancel();
    expect(seen, [
      ReadingStatus.ready,
      ReadingStatus.reading,
      ReadingStatus.paused,
    ]);
  });
}
