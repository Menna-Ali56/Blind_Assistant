import 'dart:async';

import '../../../../core/audio/audio_format.dart';
import '../../../../core/audio/utterance_recorder.dart';
import '../../../../core/errors/errors.dart';
import '../../../../core/tasks/task_controller.dart';
import '../../../../core/tasks/task_handle.dart';
import '../../domain/entities/command_outcome.dart';
import '../../domain/interaction/utterance_processor.dart';
import '../../domain/interaction/voice_event.dart';

/// Runs the recording and the understanding of one voice turn
class VoiceTurnTasks {
  VoiceTurnTasks({
    required this._tasks,
    required this._processor,
    required this._newRecorder,
    required this._dispatch,
    required this.processingTimeout,
  });

  static const Duration releaseTimeout = Duration(seconds: 2);
  static const String captureKey = 'voice_capture';
  static const String processKey = 'voice_process';

  final TaskController _tasks;
  final UtteranceProcessor _processor;
  final UtteranceRecorder Function() _newRecorder;
  final void Function(VoiceEvent event) _dispatch;
  final Duration processingTimeout;

  TaskHandle<Result<AudioClip>>? _captureHandle;
  Future<void>? _captureReleased;
  TaskHandle<Result<CommandOutcome>>? _processHandle;

  void beginCapture() {
    final released = Completer<void>();
    _captureReleased = released.future;
    final handle = _tasks.start<Result<AudioClip>>((token) async {
      try {
        return await _newRecorder().record(cancel: token);
      } finally {
        released.complete();
      }
    }, key: captureKey);
    _captureHandle = handle;
    unawaited(
      handle.result.then((outer) {
        // Cancelled or replaced by us: the state machine already moved on.
        if (!identical(_captureHandle, handle)) return;
        _captureHandle = null;
        _flatten(outer).fold<void>(
          onSuccess: (clip) => _dispatch(CaptureCompleted(clip)),
          onFailure: (failure) => _dispatch(CaptureFailed(failure)),
        );
      }),
    );
  }

  Future<void> cancelCapture() async {
    _captureHandle?.cancel();
    _captureHandle = null;
    final released = _captureReleased;
    _captureReleased = null;
    if (released == null) return;
    await released.timeout(releaseTimeout, onTimeout: () {});
  }

  void beginProcessing(AudioClip clip) {
    final handle = _tasks.start<Result<CommandOutcome>>(
      (token) => _processor.process(clip, cancel: token),
      key: processKey,
      timeout: processingTimeout,
    );
    _processHandle = handle;
    unawaited(
      handle.result.then((outer) {
        if (!identical(_processHandle, handle)) return;
        _processHandle = null;
        _flatten(outer).fold<void>(
          onSuccess: (outcome) => _dispatch(ReplyReady(outcome)),
          onFailure: (failure) => _dispatch(ProcessingFailed(failure)),
        );
      }),
    );
  }

  void cancelProcessing() {
    _processHandle?.cancel();
    _processHandle = null;
  }

  void cancelAll() {
    _captureHandle?.cancel();
    _captureHandle = null;
    cancelProcessing();
  }
}

Result<T> _flatten<T>(Result<Result<T>> outer) => outer.fold<Result<T>>(
  onSuccess: (inner) => inner,
  onFailure: (failure) => ResultFailure<T>(failure),
);
