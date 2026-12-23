import '../../../core/output/output_coordinator.dart';
import '../../../core/output/output_message.dart';
import '../contracts/ocr_document.dart';
import 'ocr_flow_policy.dart';
import 'ocr_pages.dart';
import 'texts/ocr_flow_texts.dart';
import 'texts/ocr_flow_texts_lookup.dart';

class OcrFlowVoice {
  OcrFlowVoice({required this._output, required this._languageCode});

  final OutputCoordinator _output;
  final String Function() _languageCode;

  OcrFlowTexts get _texts => ocrFlowTextsFor(_languageCode());

  void recognizing() => _say(_texts.recognizing);

  void pageKept(int count) => _say(_texts.pageKept(count));

  OcrDocument join(OcrPages pages) =>
      pages.join(title: _texts.pageTitle, languageCode: _languageCode());

  void _say(String text) => _output.submit(
    OutputMessage(
      text: text,
      languageCode: _languageCode(),
      key: OcrFlowPolicy.messageKey,
      ownerId: OcrFlowPolicy.ownerId,
    ),
  );

  void cancel() => _output.cancelOwner(OcrFlowPolicy.ownerId);
}
