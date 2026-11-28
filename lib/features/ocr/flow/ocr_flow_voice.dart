import '../../../core/output/output_coordinator.dart';
import '../../../core/output/output_message.dart';
import 'ocr_flow_policy.dart';
import 'texts/ocr_flow_texts_lookup.dart';

class OcrFlowVoice {
  OcrFlowVoice({required this._output, required this._languageCode});

  final OutputCoordinator _output;
  final String Function() _languageCode;

  void recognizing() => _output.submit(
    OutputMessage(
      text: ocrFlowTextsFor(_languageCode()).recognizing,
      languageCode: _languageCode(),
      key: OcrFlowPolicy.messageKey,
      ownerId: OcrFlowPolicy.ownerId,
    ),
  );

  void cancel() => _output.cancelOwner(OcrFlowPolicy.ownerId);
}
