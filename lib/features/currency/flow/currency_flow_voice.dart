import '../../../core/inference/currency_result.dart';
import '../../../core/output/output_channel.dart';
import '../../../core/output/output_coordinator.dart';
import '../../../core/output/output_message.dart';
import '../../../core/output/output_priority.dart';
import 'currency_flow_policy.dart';
import 'texts/currency_flow_texts.dart';
import 'texts/currency_flow_texts_lookup.dart';

class CurrencyFlowVoice {
  CurrencyFlowVoice({required this._output, required this._languageCode});

  final OutputCoordinator _output;
  final String Function() _languageCode;
  bool _noteSaid = false;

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

  /// The note about the estimate is heard once each time the app is opened
  void result(CurrencyResult result) {
    final amount = currencyAmountText(_texts, result);
    _say(
      _noteSaid ? amount : '$amount. ${_texts.estimateNote}',
      key: CurrencyFlowPolicy.resultKey,
      owner: CurrencyFlowPolicy.outputOwner,
      haptic: OutputHaptic.light,
    );
    _noteSaid = true;
  }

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
      priority: owner == CurrencyFlowPolicy.statusOwner
          ? OutputPriority.normal
          : OutputPriority.reply,
      haptic: haptic,
      key: key,
      ownerId: owner,
    ),
  );
}
