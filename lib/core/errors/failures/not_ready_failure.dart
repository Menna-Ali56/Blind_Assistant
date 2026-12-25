import 'failure.dart';

/// The screen is built and its service is not there yet
/// Trying again does not help so no retry is offered
class NotReadyFailure extends Failure {
  const NotReadyFailure()
    : super(messageKey: 'feature_not_ready', code: 'feature_not_ready');
}
