import '../../camera_capture/domain/entities/camera_subject.dart';

abstract final class CurrencyFlowPolicy {
  static const int maxAttempts = 3;

  /// The camera takes this many photos with one tap
  static final int agreeingFrames = CameraSubject.currency.frames;
  static const String reportSource = 'currency_flow';

  /// Owns "recognizing", dropped when the flow ends
  static const String statusOwner = 'currency_status';
  static const String statusKey = 'currency_status';

  /// Owns the answer, which must outlive the flow
  static const String outputOwner = 'currency_output';
  static const String resultKey = 'currency_result';
  static const String unsureKey = 'currency_unsure';
}
