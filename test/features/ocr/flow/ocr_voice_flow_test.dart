import 'package:baseer/core/errors/supervisors/error_supervisor.dart';
import 'package:baseer/features/ocr/flow/open_ocr_command.dart';
import 'package:baseer/features/voice_assistant/domain/entities/parsed_command.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_registry.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_router.dart';
import 'package:baseer/features/voice_assistant/ocr_commands.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes_flow.dart';
import 'ocr_flow_harness.dart';

String _english() => 'en';

void main() {
  test('read by voice goes from camera to reading and then pauses', () async {
    final h = OcrFlowHarness(
      photos: [photo],
      metrics: [sharp],
      reads: [readableDocument],
    );

    final registry = CommandRegistry()
      ..add(OpenOcrCommand(flow: () => h.flow))
      ..add(
        OcrCommands(
          reading: () => h.reading,
          cancelFlow: h.flow.cancel,
          languageCode: _english,
        ),
      );

    final router = CommandRouter(
      registry: registry,
      output: h.output,
      supervisor: ErrorSupervisor(),
      languageCode: _english,
    );

    router.onCommand(const ParsedCommand(id: 'OPEN_CAMERA_OCR'));

    await pumpEventQueue();

    expect(h.reading.calls, ['cancel', 'load', 'start']);

    router.onCommand(const ParsedCommand(id: OcrCommandIds.pause));

    await pumpEventQueue();

    expect(h.reading.calls.last, 'pause');
    expect(h.said('paused'), isTrue);
  });

  test('a bad photo by voice is spoken and the user can retake', () async {
    final h = OcrFlowHarness(
      photos: [photo, photo],
      metrics: [blurry, sharp],
      reads: [readableDocument, readableDocument],
    );

    final registry = CommandRegistry()..add(OpenOcrCommand(flow: () => h.flow));

    CommandRouter(
      registry: registry,
      output: h.output,
      supervisor: ErrorSupervisor(),
      languageCode: _english,
    ).onCommand(const ParsedCommand(id: 'OPEN_CAMERA_OCR'));

    await pumpEventQueue();

    expect(h.said('not clear'), isTrue);
    expect(h.reading.calls.last, 'start');
  });
}
