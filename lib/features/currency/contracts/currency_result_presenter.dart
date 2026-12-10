import '../../../core/inference/currency_result.dart';

abstract interface class CurrencyResultPresenter {
  Future<bool> show(CurrencyResult result);
}
