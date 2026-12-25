import '../../../core/constants/app_defaults.dart';
import '../../../core/errors/result/result.dart';
import '../../../core/inference/currency_result.dart';
import '../../camera/domain/entities/captured_image.dart';
import 'currency_flow_policy.dart';
import 'currency_lane_reader.dart';

/// Gives a value only when enough photos in a row show the same note
class AgreedCurrencyReader {
  const AgreedCurrencyReader(this._reader);

  final CurrencyLaneReader _reader;

  /// Gives null when a photo is unclear or the photos do not agree
  Future<Result<CurrencyResult?>> read(
    CapturedImage image, {
    required bool Function() isStopped,
  }) async {
    final frames = image.frames.take(CurrencyFlowPolicy.agreeingFrames);
    if (frames.length < CurrencyFlowPolicy.agreeingFrames) {
      return const ResultSuccess(null);
    }
    CurrencyResult? agreed;
    for (final frame in frames) {
      if (isStopped()) return const ResultSuccess(null);
      final outcome = await _reader.read(frame);
      if (outcome case ResultFailure<CurrencyResult>(:final failure)) {
        return ResultFailure(failure);
      }
      final seen = (outcome as ResultSuccess<CurrencyResult>).data;
      if (seen.confidence < AppDefaults.localConfidenceThreshold ||
          (agreed != null && !_isSameNote(agreed, seen))) {
        return const ResultSuccess(null);
      }
      agreed ??= seen;
    }
    return ResultSuccess(agreed);
  }

  bool _isSameNote(CurrencyResult a, CurrencyResult b) =>
      a.denomination == b.denomination && a.currency == b.currency;
}
