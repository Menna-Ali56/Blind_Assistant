import 'failure.dart';

/// A feature the user relies on went silent, see SafetyWatchdog
class StallFailure extends Failure {
  const StallFailure()
    : super(messageKey: 'stalled', code: 'stalled', isRetryable: true);
}
