import '../feedback/feedback_cue.dart';
import 'output_channel.dart';
import 'output_priority.dart';

typedef VoidAction = void Function();

class OutputMessage {
  const OutputMessage({
    required this.text,
    required this.languageCode,
    this.priority = OutputPriority.normal,
    this.haptic = OutputHaptic.none,
    this.key,
    this.ownerId,
    this.expiresAfter,
    this.cue,
    this.onHeard,
  });

  final String text;
  final String languageCode;
  final OutputPriority priority;
  final OutputHaptic haptic;

  final String? key;

  final String? ownerId;

  final Duration? expiresAfter;

  /// Its own sound, or the sound of its priority when empty
  final FeedbackCue? cue;

  /// Runs when the text was spoken to its end without a cut or an error
  final VoidAction? onHeard;

  /// A newer message of the same topic takes the place of the older one
  bool sameTopic(OutputMessage other) => key != null && key == other.key;

  bool sameSpeech(OutputMessage other) =>
      text == other.text &&
      languageCode == other.languageCode &&
      key == other.key &&
      ownerId == other.ownerId;

  bool isBelow(OutputMessage other) => priority.index < other.priority.index;

  /// Only urgent speech may cut a sentence that is being spoken now
  bool cuts(OutputMessage active) =>
      priority.interrupts(active.priority) ||
      (priority.isUrgent && sameTopic(active) && !isBelow(active));
}
