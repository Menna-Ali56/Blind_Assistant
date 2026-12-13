import 'package:baseer/features/object_detection/contracts/detection_controller.dart';
import 'package:baseer/features/voice_assistant/detection_commands.dart';
import 'package:baseer/features/voice_assistant/detection_commands/texts/detection_command_texts_ar.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_registry.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeDetection implements DetectionController {
  _FakeDetection(this.status);

  final List<String> calls = [];

  @override
  final DetectionStatus status;

  @override
  void restart() => calls.add('restart');

  @override
  void pause() => calls.add('pause');

  @override
  void resume() => calls.add('resume');

  @override
  void repeat() => calls.add('repeat');

  @override
  void stop() => calls.add('stop');
}

class _Setup {
  _Setup(DetectionStatus status, {String language = 'en'})
    : detection = _FakeDetection(status) {
    registry.add(
      DetectionCommands(
        detection: () => detection,
        languageCode: () => language,
      ),
    );
  }

  final _FakeDetection detection;
  final CommandRegistry registry = CommandRegistry();

  Future<String?> run(String id) async =>
      (await registry.find(id)!.run(const {})).spoken;
}

void main() {
  test('every detection command id is registered', () {
    final setup = _Setup(DetectionStatus.unavailable);
    expect(setup.registry.ids, unorderedEquals(DetectionCommandIds.all));
  });

  test('each command calls the screen in a fitting state', () async {
    const fitting = {
      DetectionCommandIds.start: DetectionStatus.stopped,
      DetectionCommandIds.pause: DetectionStatus.running,
      DetectionCommandIds.resume: DetectionStatus.paused,
      DetectionCommandIds.repeat: DetectionStatus.running,
      DetectionCommandIds.stop: DetectionStatus.running,
    };
    const calls = {
      DetectionCommandIds.start: 'restart',
      DetectionCommandIds.pause: 'pause',
      DetectionCommandIds.resume: 'resume',
      DetectionCommandIds.repeat: 'repeat',
      DetectionCommandIds.stop: 'stop',
    };
    for (final id in DetectionCommandIds.all) {
      final setup = _Setup(fitting[id]!);
      await setup.run(id);
      expect(setup.detection.calls, [calls[id]], reason: id);
    }
  });

  test('pause and resume confirm by voice, the rest stay quiet', () async {
    final pause = _Setup(DetectionStatus.running);
    expect(await pause.run(DetectionCommandIds.pause), contains('paused'));
    final resume = _Setup(DetectionStatus.paused);
    expect(await resume.run(DetectionCommandIds.resume), contains('back on'));

    expect(
      await _Setup(DetectionStatus.running).run(DetectionCommandIds.repeat),
      isNull,
    );
    expect(
      await _Setup(DetectionStatus.running).run(DetectionCommandIds.stop),
      isNull,
    );
    expect(
      await _Setup(DetectionStatus.stopped).run(DetectionCommandIds.start),
      isNull,
    );
  });

  test('repeat and stop still work while paused or starting', () async {
    final repeat = _Setup(DetectionStatus.paused);
    await repeat.run(DetectionCommandIds.repeat);
    expect(repeat.detection.calls, ['repeat']);

    final stop = _Setup(DetectionStatus.starting);
    await stop.run(DetectionCommandIds.stop);
    expect(stop.detection.calls, ['stop']);
  });

  test('a command in the wrong state is refused and not run', () async {
    final paused = _Setup(DetectionStatus.paused);
    expect(
      await paused.run(DetectionCommandIds.pause),
      contains('not available'),
    );
    final running = _Setup(DetectionStatus.running);
    expect(
      await running.run(DetectionCommandIds.resume),
      contains('not available'),
    );
    final stopped = _Setup(DetectionStatus.stopped);
    expect(
      await stopped.run(DetectionCommandIds.stop),
      contains('not available'),
    );
    final started = _Setup(DetectionStatus.running);
    expect(
      await started.run(DetectionCommandIds.start),
      contains('not available'),
    );

    for (final setup in [paused, running, stopped, started]) {
      expect(setup.detection.calls, isEmpty);
    }
  });

  test('with no detection screen open every command says so', () async {
    for (final id in DetectionCommandIds.all) {
      final setup = _Setup(DetectionStatus.unavailable);
      expect(await setup.run(id), contains('not open'), reason: id);
      expect(setup.detection.calls, isEmpty, reason: id);
    }
  });

  test('answers come in Arabic when the language is Arabic', () async {
    final setup = _Setup(DetectionStatus.running, language: 'ar');
    expect(
      await setup.run(DetectionCommandIds.pause),
      arabicDetectionCommandTexts.paused,
    );
  });
}
