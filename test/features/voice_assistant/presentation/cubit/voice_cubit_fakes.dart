import 'dart:async';
import 'dart:typed_data';

import 'package:baseer/core/audio/audio_capture.dart';
import 'package:baseer/core/audio/audio_format.dart';
import 'package:baseer/core/audio/utterance_recorder.dart';
import 'package:baseer/core/errors/failures/cancelled_failure.dart';
import 'package:baseer/core/errors/failures/failure.dart';
import 'package:baseer/core/errors/result/result.dart';
import 'package:baseer/core/feedback/cue_output.dart';
import 'package:baseer/core/feedback/feedback_cue.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/features/voice_assistant/domain/entities/command_outcome.dart';
import 'package:baseer/features/voice_assistant/domain/interaction/spoken_reply.dart';
import 'package:baseer/features/voice_assistant/domain/interaction/standby_control.dart';
import 'package:baseer/features/voice_assistant/domain/interaction/utterance_processor.dart';

class FakeVoiceStandby implements StandbyControl {
  final List<String> calls = [];

  @override
  bool isAvailable = true;

  @override
  Future<void> start() async => calls.add('start');

  @override
  Future<void> stop() async => calls.add('stop');
}

class FakeVoiceSpeech implements SpokenReply {
  final List<String> said = [];
  Completer<void> _quiet = Completer<void>();
  int stops = 0;

  void finish() {
    if (!_quiet.isCompleted) _quiet.complete();
  }

  @override
  Future<void> say(String text, {required String languageCode}) {
    said.add(text);
    _quiet = Completer<void>();
    return _quiet.future;
  }

  @override
  Future<void> whenIdle() {
    _quiet = Completer<void>();
    return _quiet.future;
  }

  @override
  Future<void> stop() async {
    stops++;
    finish();
  }
}

class FakeVoiceCues implements CueOutput {
  final List<FeedbackCue> played = [];

  @override
  Future<void> play(FeedbackCue cue) async => played.add(cue);

  @override
  Future<void> cancel() async {}
}

class IdleCapture implements AudioCapture {
  @override
  bool get isCapturing => false;

  @override
  Stream<Uint8List> get chunks => const Stream<Uint8List>.empty();

  @override
  Stream<Failure> get failures => const Stream<Failure>.empty();

  @override
  Future<Result<void>> start() async => const ResultSuccess<void>(null);

  @override
  Future<Result<AudioClip>> stop() async =>
      ResultSuccess<AudioClip>(AudioClip(Uint8List(0)));

  @override
  Future<void> cancel() async {}

  @override
  Future<void> dispose() async {}
}

/// Records until the test finishes it, or until it is cancelled.
class FakeVoiceRecorder extends UtteranceRecorder {
  FakeVoiceRecorder() : super(IdleCapture());

  Completer<Result<AudioClip>>? _pending;
  int recordings = 0;

  void finishWith(Result<AudioClip> result) => _pending?.complete(result);

  @override
  Future<Result<AudioClip>> record({TaskCancelToken? cancel}) {
    recordings++;
    final pending = Completer<Result<AudioClip>>();
    _pending = pending;
    cancel?.whenCancelled.then((_) {
      if (!pending.isCompleted) {
        pending.complete(const ResultFailure<AudioClip>(CancelledFailure()));
      }
    });
    return pending.future;
  }
}

class FakeVoiceProcessor implements UtteranceProcessor {
  FakeVoiceProcessor(this.reply);

  Result<CommandOutcome> reply;
  int calls = 0;

  @override
  Future<Result<CommandOutcome>> process(
    AudioClip clip, {
    required TaskCancelToken cancel,
  }) async {
    calls++;
    return reply;
  }
}
