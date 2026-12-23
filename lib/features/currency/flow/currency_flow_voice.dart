import '../../../core/inference/currency_result.dart';
import '../../../core/output/output_channel.dart';
import '../../../core/output/output_coordinator.dart';
import '../../../core/output/output_message.dart';
import 'currency_flow_policy.dart';
import 'texts/currency_flow_texts.dart';
import 'texts/currency_flow_texts_lookup.dart';

class CurrencyFlowVoice {
  CurrencyFlowVoice({required this._output, required this._languageCode});

  final OutputCoordinator _output;
  final String Function() _languageCode;

  CurrencyFlowTexts get _texts => currencyFlowTextsFor(_languageCode());

  void recognizing() => _say(
    _texts.recognizing,
    key: CurrencyFlowPolicy.statusKey,
    owner: CurrencyFlowPolicy.statusOwner,
  );

  void notSure() => _say(
    _texts.notSure,
    key: CurrencyFlowPolicy.unsureKey,
    owner: CurrencyFlowPolicy.outputOwner,
    haptic: OutputHaptic.light,
  );

  void gaveUp() => _say(
    _texts.gaveUp,
    key: CurrencyFlowPolicy.unsureKey,
    owner: CurrencyFlowPolicy.outputOwner,
    haptic: OutputHaptic.light,
  );

  void result(CurrencyResult result) => _say(
    currencyAmountText(_texts, result),
    key: CurrencyFlowPolicy.resultKey,
    owner: CurrencyFlowPolicy.outputOwner,
    haptic: OutputHaptic.light,
  );

  void cancelStatus() => _output.cancelOwner(CurrencyFlowPolicy.statusOwner);

  void cancelAll() {
    cancelStatus();
    _output.cancelOwner(CurrencyFlowPolicy.outputOwner);
  }

  void _say(
    String text, {
    required String key,
    required String owner,
    OutputHaptic haptic = OutputHaptic.none,
  }) => _output.submit(
    OutputMessage(
      text: text,
      languageCode: _languageCode(),
      haptic: haptic,
      key: key,
      ownerId: owner,
    ),
  );
}
