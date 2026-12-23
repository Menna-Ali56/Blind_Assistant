/// The four speech levels of the warning flow from lowest to highest
enum OutputPriority {
  /// L4 plays only when everything is quiet
  low,

  /// L3 waits for the end of the sentence being spoken
  normal,

  /// L2 cuts L3 and L4 and routine reading
  high,

  /// L1 cuts everything below it
  critical;

  bool get isUrgent => index >= high.index;

  bool interrupts(OutputPriority other) => isUrgent && index > other.index;
}
