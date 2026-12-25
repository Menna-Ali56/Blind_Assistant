import 'dart:async';

import '../../domain/interaction/spoken_reply.dart';

/// Speaks a reply and tells when the newest one ended
class VoiceReplyTracker {
  VoiceReplyTracker({
    required this._speech,
    required this._languageCode,
    required this._onEnded,
    required this._onError,
  });

  final SpokenReply _speech;
  final String Function() _languageCode;
  final void Function() _onEnded;
  final void Function(Object error, StackTrace stackTrace) _onError;
  int _run = 0;

  void say(String text) =>
      _track(() => _speech.say(text, languageCode: _languageCode()));

  void waitUntilQuiet() => _track(_speech.whenIdle);

  Future<void> stop() {
    _run++;
    return _speech.stop();
  }

  void _track(Future<void> Function() speak) {
    unawaited(_untilQuiet(++_run, speak));
  }

  Future<void> _untilQuiet(int run, Future<void> Function() speak) async {
    try {
      await speak();
    } catch (error, stackTrace) {
      _onError(error, stackTrace);
    }
    if (run == _run) _onEnded();
  }
}
