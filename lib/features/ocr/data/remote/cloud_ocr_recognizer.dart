import '../../../../core/errors/exceptions/model_exception.dart';
import '../../../../core/errors/exceptions/ocr_exception.dart';
import '../../../../core/errors/failures/api_failure.dart';
import '../../../../core/errors/failures/cancelled_failure.dart';
import '../../../../core/errors/failures/failure.dart';
import '../../../../core/errors/handlers/error_handler.dart';
import '../../../../core/execution/execution.dart';
import '../../../../core/network/image_payload_encoder.dart';
import '../../../camera/domain/entities/captured_image.dart';
import '../../contracts/cancellable_ocr_recognizer.dart';
import '../../contracts/ocr_document.dart';
import '../../contracts/ocr_recognizer.dart';
import 'async_ocr_reader.dart';
import 'ocr_api.dart';
import 'ocr_constants.dart';
import 'ocr_document_mapper.dart';

class CloudOcrRecognizer implements OcrRecognizer, CancellableOcrRecognizer {
  const CloudOcrRecognizer({
    required ExecutionRouter router,
    required ImagePayloadEncoder encoder,
    required OcrApi api,
    required ErrorHandler errors,
    required String Function() languageCode,
    AsyncOcrReader? asyncReader,
  }) : this._init(router, encoder, api, errors, languageCode, asyncReader);

  const CloudOcrRecognizer._init(
    this._router,
    this._encoder,
    this._api,
    this._errors,
    this._languageCode,
    this._asyncReader,
  );

  final ExecutionRouter _router;
  final ImagePayloadEncoder _encoder;
  final OcrApi _api;
  final ErrorHandler _errors;
  final String Function() _languageCode;
  final AsyncOcrReader? _asyncReader;

  @override
  void cancel() => _asyncReader?.cancel();

  @override
  Future<OcrDocument> recognize(
    CapturedImage image, {
    required ExecutionLane lane,
  }) async {
    if (lane == ExecutionLane.local) throw const ModelException();
    final decision = _router.route(ExecutionFeature.documentReading);
    if (decision is Unavailable) throw decision.toFailure();
    if (decision is RunLocal) throw const ModelException();
    final encoded = await _encoder.encode(image);
    final dataUri = encoded.fold(
      onSuccess: (value) => value,
      onFailure: (failure) => throw failure,
    );
    final reader = _asyncReader;
    final result = await _errors.guard(
      () => reader == null ? _api.read(dataUri) : reader.read(dataUri),
      context: OcrCloudConstants.logContext,
    );
    return result.fold(
      onSuccess: (ocr) =>
          OcrDocumentMapper.fromResult(ocr, languageCode: _languageCode()),
      onFailure: (failure) => failure is CancelledFailure
          ? const OcrDocument()
          : throw _mapFailure(failure),
    );
  }

  Object _mapFailure(Failure failure) {
    if (failure is ApiFailure &&
        failure.errorCode == OcrCloudConstants.noTextErrorCode) {
      return const OcrException.noText();
    }
    return failure;
  }
}
