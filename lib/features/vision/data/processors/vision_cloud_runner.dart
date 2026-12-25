import '../../../../core/errors/failures/model_failure.dart';
import '../../../../core/errors/handlers/error_handler.dart';
import '../../../../core/errors/result/result.dart';
import '../../../../core/execution/execution.dart';
import '../../../../core/network/image_payload_encoder.dart';
import '../../../camera/domain/entities/captured_image.dart';
import '../remote/vision_constants.dart';

/// Enforces execution policy image compression and typed cloud calls
class VisionCloudRunner {
  const VisionCloudRunner({
    required ExecutionRouter router,
    required ImagePayloadEncoder encoder,
    required ErrorHandler errors,
  }) : this._init(router, encoder, errors);

  const VisionCloudRunner._init(this._router, this._encoder, this._errors);

  final ExecutionRouter _router;
  final ImagePayloadEncoder _encoder;
  final ErrorHandler _errors;

  Future<Result<T>> run<T>({
    required ExecutionFeature feature,
    required CapturedImage image,
    required Future<T> Function(String imageBase64) call,
  }) async {
    final decision = _router.route(feature);
    if (decision is Unavailable) return ResultFailure<T>(decision.toFailure());
    // the phone model comes first and this call is what follows a weak answer
    if (decision is RunLocal && _router.fallback(feature) is! RunCloud) {
      return ResultFailure<T>(const ModelFailure());
    }
    final encoded = await _encoder.encode(image);
    return encoded.fold<Future<Result<T>>>(
      onSuccess: (uri) =>
          _errors.guard(() => call(uri), context: VisionConstants.logContext),
      onFailure: (failure) async => ResultFailure<T>(failure),
    );
  }
}
