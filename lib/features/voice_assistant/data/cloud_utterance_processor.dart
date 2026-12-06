import '../../../core/audio/audio_format.dart';
import '../../../core/constants/app_languages.dart';
import '../../../core/errors/errors.dart';
import '../../../core/execution/execution.dart';
import '../../../core/tasks/task_cancel_token.dart';
import '../domain/entities/command_outcome.dart';
import '../domain/interaction/utterance_processor.dart';
import 'remote/voice_api.dart';
import 'voice_action_runner.dart';

class CloudUtteranceProcessor implements UtteranceProcessor {
  CloudUtteranceProcessor({
    required ExecutionRouter router,
    required VoiceApi api,
    required VoiceActionRunner actions,
    required ErrorHandler errors,
    required String Function() languageCode,
  }) : this._init(router, api, actions, errors, languageCode);

  CloudUtteranceProcessor._init(
    this._router,
    this._api,
    this._actions,
    this._errors,
    this._languageCode,
  );

  static const String _logContext = 'cloud_utterance';

  final ExecutionRouter _router;
  final VoiceApi _api;
  final VoiceActionRunner _actions;
  final ErrorHandler _errors;
  final String Function() _languageCode;

  @override
  Future<Result<CommandOutcome>> process(
    AudioClip clip, {
    required TaskCancelToken cancel,
  }) async {
    final decision = _router.route(ExecutionFeature.conversationalAsr);
    if (decision is Unavailable) {
      return ResultFailure<CommandOutcome>(decision.toFailure());
    }
    return _errors.guard(() => _run(clip, cancel), context: _logContext);
  }

  Future<CommandOutcome> _run(AudioClip clip, TaskCancelToken cancel) async {
    final locale = AppLanguages.localeOf(_languageCode());
    final heard = await _api.transcribe(clip, locale: locale, cancel: cancel);
    cancel.throwIfCancelled();
    final command = await _api.command(
      heard.transcript,
      locale: locale,
      cancel: cancel,
    );
    cancel.throwIfCancelled();
    return _actions.run(command);
  }
}
