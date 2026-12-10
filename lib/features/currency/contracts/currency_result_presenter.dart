import '../../../core/inference/currency_result.dart';

abstract interface class CurrencyResultPresenter {
  /// Shows the result. Gives true when the user asks to scan another note
  Future<bool> show(CurrencyResult result);
}
