import 'dart:async';

import '../errors/errors.dart';
import '../feedback/feedback_cue.dart';
import 'output_channel.dart';
import 'output_coordinator.dart';
import 'output_message.dart';
import 'output_priority.dart';

class ErrorOutputBridge {
  ErrorOutputBridge({
    required this._supervisor,
    required this._coordinator,
    required this._languageCode,
    this._messages = const ErrorMessageMapper(),
  });

  static const String ownerKeyPrefix = 'error:';

  final ErrorSupervisor _supervisor;
  final OutputCoordinator _coordinator;
  final String Function() _languageCode;
  final ErrorMessageMapper _messages;
  StreamSubscription<ErrorReport>? _subscription;

  void start() {
    _subscription ??= _supervisor.reports
        .where((report) => report.shouldAnnounce)
        .listen(_onReport);
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  void _onReport(ErrorReport report) {
    final languageCode = _languageCode();
    final presentation = ErrorPresentation.from(
      report.failure,
      languageCode: languageCode,
      messages: _messages,
    );
    if (presentation.isSilent) return;
    _coordinator.submit(
      OutputMessage(
        text: presentation.spoken,
        languageCode: languageCode,
        priority: _priorityOf(report),
        haptic: _hapticOf(report.severity),
        key: '$ownerKeyPrefix${report.failure.code}',
        cue: _cueOf(report),
      ),
    );
  }

  /// Warnings that went silent are a danger, other errors answer the user
  OutputPriority _priorityOf(ErrorReport report) {
    if (report.failure is StallFailure) return OutputPriority.high;
    return switch (report.severity) {
      ErrorSeverity.info => OutputPriority.low,
      ErrorSeverity.warning || ErrorSeverity.error => OutputPriority.reply,
      ErrorSeverity.critical => OutputPriority.critical,
    };
  }

  /// A safety stop and a critical error keep their warning sound
  FeedbackCue? _cueOf(ErrorReport report) {
    if (report.failure is StallFailure) return null;
    return switch (report.severity) {
      ErrorSeverity.warning || ErrorSeverity.error => FeedbackCue.error,
      ErrorSeverity.info || ErrorSeverity.critical => null,
    };
  }

  OutputHaptic _hapticOf(ErrorSeverity severity) => switch (severity) {
    ErrorSeverity.info => OutputHaptic.none,
    ErrorSeverity.warning => OutputHaptic.light,
    ErrorSeverity.error || ErrorSeverity.critical => OutputHaptic.heavy,
  };
}
