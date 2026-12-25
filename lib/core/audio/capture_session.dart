import 'dart:async';
import 'dart:typed_data';

import '../errors/errors.dart';

/// Holds everything that must be closed when one recording ends
class CaptureSession {
  CaptureSession(this._errors, this._logContext);

  final ErrorHandler _errors;
  final String _logContext;
  StreamSubscription<Uint8List>? mic;
  StreamSubscription<void>? interruptions;
  Timer? limit;

  /// The interruption listener closes on its own because it may be the one
  /// that asked to end the recording
  Future<void> close() async {
    limit?.cancel();
    limit = null;
    final micSub = mic;
    mic = null;
    final interruptSub = interruptions;
    interruptions = null;
    await _cancel(micSub);
    unawaited(_cancel(interruptSub));
  }

  Future<void> _cancel(StreamSubscription<void>? subscription) async {
    if (subscription == null) return;
    await _errors.guard<void>(subscription.cancel, context: _logContext);
  }
}
