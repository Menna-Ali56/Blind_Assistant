import 'package:baseer/features/ocr/contracts/reading_status.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_registry.dart';
import 'package:baseer/features/voice_assistant/ocr_commands.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../ocr/flow/fakes_reading.dart';

String _english() => 'en';

class _Setup {
  _Setup(ReadingStatus status) : reading = FakeReading(status) {
    registry.add(
      OcrCommands(
        reading: () => reading,
        cancelFlow: () => cancelled++,
        languageCode: _english,
      ),
    );
  }

  final FakeReading reading;
  final CommandRegistry registry = CommandRegistry();
  int cancelled = 0;

  Future<String?> run(String id) async =>
      (await registry.find(id)!.run(const {})).spoken;
}

void main() {
  test('every ocr command id is registered', () {
    final setup = _Setup(ReadingStatus.empty);
    expect(setup.registry.ids, unorderedEquals(OcrCommandIds.all));
  });

  test('each command calls the controller in a fitting state', () async {
    const fitting = {
      OcrCommandIds.read: ReadingStatus.ready,
      OcrCommandIds.pause: ReadingStatus.reading,
      OcrCommandIds.resume: ReadingStatus.paused,
      OcrCommandIds.repeat: ReadingStatus.reading,
      OcrCommandIds.nextLine: ReadingStatus.reading,
      OcrCommandIds.cancel: ReadingStatus.paused,
    };
    const calls = {
      OcrCommandIds.read: 'start',
      OcrCommandIds.pause: 'pause',
      OcrCommandIds.resume: 'resume',
      OcrCommandIds.repeat: 'repeat',
      OcrCommandIds.nextLine: 'next_line',
      OcrCommandIds.cancel: 'cancel',
    };
    for (final id in OcrCommandIds.all) {
      final setup = _Setup(fitting[id]!);
      await setup.run(id);
      expect(setup.reading.calls, [calls[id]], reason: id);
    }
  });

  test('pause and cancel confirm by voice', () async {
    final pause = _Setup(ReadingStatus.reading);
    expect(await pause.run(OcrCommandIds.pause), contains('paused'));
    final cancel = _Setup(ReadingStatus.reading);
    expect(await cancel.run(OcrCommandIds.cancel), contains('cancelled'));
    expect(cancel.cancelled, 1);
  });

  test('a command in the wrong state is refused and not run', () async {
    final empty = _Setup(ReadingStatus.empty);
    expect(await empty.run(OcrCommandIds.repeat), contains('no text'));
    final reading = _Setup(ReadingStatus.reading);
    expect(await reading.run(OcrCommandIds.resume), contains('not available'));
    expect(empty.reading.calls, isEmpty);
    expect(reading.reading.calls, isEmpty);
  });

  test('cancel always works even when nothing is being read', () async {
    final setup = _Setup(ReadingStatus.empty);
    await setup.run(OcrCommandIds.cancel);
    expect(setup.cancelled, 1);
    expect(setup.reading.calls, ['cancel']);
  });
}
