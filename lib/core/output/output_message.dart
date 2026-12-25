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

  /// Its own limit, or the limit of its priority when empty
  final Duration? expiresAfter;

  /// Its own sound, or the sound of its priority when empty
  final FeedbackCue? cue;

  /// Runs when the text was spoken to its end without a cut or an error
  final VoidAction? onHeard;

  Duration get life => expiresAfter ?? priority.life;

  /// A newer message of the same topic takes the place of the older one
  bool sameTopic(OutputMessage other) => key != null && key == other.key;

  bool sameSpeech(OutputMessage other) =>
      text == other.text &&
      languageCode == other.languageCode &&
      key == other.key &&
      ownerId == other.ownerId;

  bool isBelow(OutputMessage other) => priority.index < other.priority.index;

  /// Plain information never cuts, a newer answer cuts the one it replaces
  bool cuts(OutputMessage active) =>
      priority.interrupts(active.priority) ||
      (priority.index >= OutputPriority.reply.index &&
          sameTopic(active) &&
          !isBelow(active));
}
