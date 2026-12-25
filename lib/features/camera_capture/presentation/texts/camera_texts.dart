import '../../domain/entities/camera_subject.dart';
import '../cubit/camera_stage.dart';

class CameraTexts {
  const CameraTexts({
    required this.title,
    required this.previewLabel,
    required this.reviewLabel,
    required this.captureAction,
    required this.retakeAction,
    required this.useAction,
    required this.nextPageAction,
    required this.nextPageHint,
    required this.retryAction,
    required this.messages,
    required this.ready,
  });

  final String title;
  final String previewLabel;
  final String reviewLabel;
  final String captureAction;
  final String retakeAction;
  final String useAction;
  final String nextPageAction;

  /// Added to the review message when more pages can follow
  final String nextPageHint;
  final String retryAction;
  final Map<CameraStage, String> messages;
  final Map<CameraSubject, String> ready;

  String spoken(
    CameraStage stage, {
    CameraSubject subject = CameraSubject.text,
  }) => switch (stage) {
    CameraStage.ready => ready[subject]!,
    CameraStage.review when subject.hasPages =>
      '${messages[stage]!} $nextPageHint',
    _ => messages[stage]!,
  };
}
