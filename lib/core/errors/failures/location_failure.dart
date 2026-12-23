import 'failure.dart';

/// The phone could not say where it is, or not well enough to guide
class LocationFailure extends Failure {
  const LocationFailure()
    : super(
        messageKey: 'location_unavailable',
        code: 'location',
        isRetryable: true,
      );
}
