import 'output_timing.dart';

/// The speech levels from lowest to highest
enum OutputPriority {
  /// L4 plays only when everything is quiet
  low(OutputTiming.lowLife),

  /// L3 is plain information and waits for the end of the sentence
  normal(OutputTiming.infoLife),

  /// The answer to something the user asked, it cuts plain information
  reply(OutputTiming.replyLife),

  /// L2 cuts everything but danger
  high(OutputTiming.warningLife),

  /// L1 cuts everything below it
  critical(OutputTiming.warningLife);

  const OutputPriority(this.life);

  /// A sentence that waited longer is old and is not spoken
  final Duration life;

  bool get isUrgent => index >= high.index;

  bool interrupts(OutputPriority other) =>
      index >= reply.index && index > other.index;
}
