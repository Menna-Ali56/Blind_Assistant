typedef OutputErrorHandler = void Function(Object error, StackTrace stackTrace);

/// Runs output work and reports errors because speech must never throw
class OutputGuard {
  const OutputGuard(this._onError);

  final OutputErrorHandler? _onError;

  Future<void> run(Future<void> Function() action) async {
    try {
      await action();
    } catch (error, stackTrace) {
      try {
        _onError?.call(error, stackTrace);
      } catch (_) {}
    }
  }
}
