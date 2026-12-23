import 'package:baseer/core/audio/audio_format.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/features/voice_assistant/data/local_speech_transcriber.dart';
import 'package:baseer/features/voice_assistant/domain/entities/voice_command.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_provider.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeTranscriber implements LocalSpeechTranscriber {
  FakeTranscriber(this.answers);
  final List<String> answers;
  var _index = 0;

  @override
  Future<void> warmup() async {}

  @override
  Future<String> transcribe(AudioClip c, {required TaskCancelToken cancel}) =>
      Future.value(answers[_index++]);

  @override
  Future<void> dispose() async {}
}

class OneProvider implements CommandProvider {
  OneProvider(this.command);
  final VoiceCommand command;

  @override
  List<VoiceCommand> get commands => [command];
}
