import '../../../core/errors/result/result.dart';
import '../../../core/execution/execution_lane.dart';
import '../../../core/inference/currency_result.dart';
import '../../camera/domain/entities/captured_image.dart';
import '../contracts/currency_recognizer.dart';

/// Stands in for the real model until the AI team delivers it.
/// Gives fixed answers in turn, one of them with low confidence
class DemoCurrencyRecognizer implements CurrencyRecognizer {
  DemoCurrencyRecognizer({
    this.delay = const Duration(milliseconds: 400),
    List<CurrencyResult>? samples,
  }) : _samples = samples ?? defaultSamples;

  static const List<CurrencyResult> defaultSamples = [
    CurrencyResult(
      denomination: 50,
      currency: 'EGP',
      spokenAnnouncement: 'خمسين جنيه مصري',
      condition: 'good',
      confidence: 0.92,
    ),
    CurrencyResult(
      denomination: 20,
      currency: 'EGP',
      spokenAnnouncement: 'عشرين جنيه مصري',
      condition: 'worn',
      confidence: 0.35,
    ),
    CurrencyResult(
      denomination: 100,
      currency: 'EGP',
      spokenAnnouncement: 'مية جنيه مصري',
      condition: 'good',
      confidence: 0.88,
    ),
  ];

  final Duration delay;
  final List<CurrencyResult> _samples;
  int _next = 0;

  @override
  Future<Result<CurrencyResult>> recognize(
    CapturedImage image, {
    required ExecutionLane lane,
  }) async {
    await Future<void>.delayed(delay);
    return ResultSuccess(_samples[_next++ % _samples.length]);
  }
}
