/// How urgent one obstacle warning is from lowest to highest
enum WarningLevel {
  none,
  info,
  caution,
  danger;

  bool isAbove(WarningLevel other) => index > other.index;
}
