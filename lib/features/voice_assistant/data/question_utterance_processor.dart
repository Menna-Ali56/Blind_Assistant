import '../../../core/audio/audio_format.dart';
import '../../../core/errors/errors.dart';
import '../../../core/tasks/task_cancel_token.dart';
import '../domain/entities/command_outcome.dart';
import '../domain/interaction/utterance_processor.dart';

/// Understands commands on the phone and sends only the rest to the server
///
/// Without a network, consent or a working server the phone answers alone, so
/// a command never depends on the server.
class QuestionUtteranceProcessor implements UtteranceProcessor {
  const QuestionUtteranceProcessor({
    required this._commands,
    required this._questions,
  });

  final UtteranceProcessor _commands;
  final UtteranceProcessor _questions;

  @override
  Future<Result<CommandOutcome>> process(
    AudioClip clip, {
    required TaskCancelToken cancel,
  }) async {
    final onPhone = await _commands.process(clip, cancel: cancel);
    final needsServer = onPhone.fold(
      onSuccess: (outcome) => outcome.isUnanswered,
      onFailure: (_) => false,
    );
    if (!needsServer || cancel.isCancelled) return onPhone;
    final answered = await _questions.process(clip, cancel: cancel);
    return answered.isSuccess || cancel.isCancelled ? answered : onPhone;
  }
}
