import 'package:go_router/go_router.dart';

import '../../../core/inference/currency_result.dart';
import '../contracts/currency_result_presenter.dart';
import '../presentation/currency_result_route.dart';

class RouteResultPresenter implements CurrencyResultPresenter {
  const RouteResultPresenter(this._router);

  final GoRouter Function() _router;

  @override
  Future<bool> show(CurrencyResult result) async =>
      await _router().push<bool>(currencyResultPath, extra: result) ?? false;
}
