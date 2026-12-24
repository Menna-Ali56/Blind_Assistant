import 'package:flutter/foundation.dart';

import '../domain/catalog/local_intent_classifier.dart';

typedef CommandLogLine = void Function(String line);

/// Writes what was heard and what it was taken for, without any sound
///
/// The lines are for a test phone, a release build writes nothing
class CommandLog {
  const CommandLog({this._write = _writeForTests});

  static const String tag = 'baseer_command';
  static const String _none = 'none';
  static const int _digits = 2;

  final CommandLogLine _write;

  void silence() => _write('$tag heard="" action=$_none');

  void match(String heard, IntentMatch match) => _write(
    '$tag heard="$heard" action=${match.action.name} '
    'command=${match.entry?.id ?? _none} '
    'score=${match.score.toStringAsFixed(_digits)}',
  );

  /// The answer to a question like did you mean this
  void answer(String heard, String command, {required bool isYes}) => _write(
    '$tag heard="$heard" action=${isYes ? 'yes' : 'no'} command=$command',
  );

  static void _writeForTests(String line) {
    if (!kReleaseMode) debugPrint(line);
  }
}
