import 'dart:typed_data';

import 'package:baseer/core/audio/audio_format.dart';
import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/features/voice_assistant/data/question_utterance_processor.dart';
import 'package:baseer/features/voice_assistant/domain/entities/command_outcome.dart';
import 'package:baseer/features/voice_assistant/domain/interaction/utterance_processor.dart';
import 'package:flutter_test/flutter_test.dart';

class _Answers implements UtteranceProcessor {
  _Answers(this.result);

  final Result<CommandOutcome> result;
  int asked = 0;

  @override
  Future<Result<CommandOutcome>> process(
    AudioClip clip, {
    required TaskCancelToken cancel,
  }) async {
    asked++;
    return result;
  }
}

void main() {
  const command = ResultSuccess(CommandOutcome(spoken: 'paused'));
  const unanswered = ResultSuccess(
    CommandOutcome(spoken: 'not a command', isUnanswered: true),
  );
  const answer = ResultSuccess(CommandOutcome(spoken: 'an answer'));

  Future<(String?, int)> ask(
    Result<CommandOutcome> phone,
    Result<CommandOutcome> server,
  ) async {
    final questions = _Answers(server);
    final result = await QuestionUtteranceProcessor(
      commands: _Answers(phone),
      questions: questions,
    ).process(AudioClip(Uint8List(2)), cancel: TaskCancelToken());
    final spoken = result.fold(
      onSuccess: (outcome) => outcome.spoken,
      onFailure: (_) => null,
    );
    return (spoken, questions.asked);
  }

  test('a command is never sent to the server', () async {
    expect(await ask(command, answer), ('paused', 0));
  });

  test('words that are no command are answered by the server', () async {
    expect(await ask(unanswered, answer), ('an answer', 1));
  });

  test('the phone answers alone when the server can not', () async {
    const failed = ResultFailure<CommandOutcome>(NetworkFailure());
    expect(await ask(unanswered, failed), ('not a command', 1));
  });
}
