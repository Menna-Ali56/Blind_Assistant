import 'package:baseer/core/feedback/cue_output.dart';
import 'package:baseer/core/feedback/feedback_cue.dart';
import 'package:baseer/core/output/output.dart';

const Duration _slowCall = Duration(milliseconds: 700);

Future<void> _wait(bool slow) =>
    slow ? Future<void>.delayed(_slowCall) : Future<void>.value();

/// Speaks for a few seconds of fake time and remembers when it began
class TimedChannel implements OutputChannel {
  TimedChannel(this._now, {this.slowStop = false});

  static const Duration sentence = Duration(seconds: 5);

  final DateTime Function() _now;
  final bool slowStop;
  final List<(String, DateTime)> _started = [];
  final Map<String, DateTime> _ended = {};
  final List<DateTime> haptics = [];
  int stops = 0;

  List<String> get texts => [for (final item in _started) item.$1];

  DateTime startOf(String text) =>
      _started.firstWhere((item) => item.$1 == text).$2;

  DateTime endOf(String text) => _ended[text]!;

  @override
  Future<void> speak(
    String text, {
    required String languageCode,
    required OutputPriority priority,
  }) async {
    _started.add((text, _now()));
    await Future<void>.delayed(sentence);
    _ended[text] = _now();
  }

  @override
  Future<void> stop() {
    stops++;
    return _wait(slowStop);
  }

  @override
  Future<void> haptic(OutputHaptic kind) async => haptics.add(_now());
}

class TimedCues implements CueOutput {
  TimedCues(this._now, {this.slow = false});

  final DateTime Function() _now;
  final bool slow;
  final Map<FeedbackCue, DateTime> _started = {};

  List<FeedbackCue> get played => _started.keys.toList();

  DateTime startOf(FeedbackCue cue) => _started[cue]!;

  @override
  Future<void> play(FeedbackCue cue) {
    _started.putIfAbsent(cue, _now);
    return _wait(slow);
  }

  @override
  Future<void> cancel() => _wait(slow);
}

class TimedFocus implements AudioFocus {
  const TimedFocus({this.slow = false});

  final bool slow;

  @override
  Future<void> acquire() => _wait(slow);

  @override
  Future<void> release() async {}

  @override
  Stream<void> get interruptions => const Stream<void>.empty();
}
