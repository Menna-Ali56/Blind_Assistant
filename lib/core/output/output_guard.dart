typedef OutputErrorHandler = void Function(Object error, StackTrace stackTrace);

/// Runs output work and reports errors because speech must never throw
class OutputGuard {
  const OutputGuard(this._onError);

  final OutputErrorHandler? _onError;

  /// Gives true when [action] ended without an error
  Future<bool> run(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } catch (error, stackTrace) {
      try {
        _onError?.call(error, stackTrace);
      } catch (_) {}
      return false;
    }
  }
}
