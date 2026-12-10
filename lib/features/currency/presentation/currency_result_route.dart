import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../core/inference/currency_result.dart';
import 'currency_result_page.dart';

const String currencyResultPath = '/currency-result';

GoRoute currencyResultRoute() => GoRoute(
  path: currencyResultPath,
  builder: (context, state) {
    final result = state.extra;
    if (result is! CurrencyResult) return const SizedBox.shrink();
    return CurrencyResultPage(
      result: result,
      onScanAgain: () => context.pop(true),
      onClose: () => context.pop(false),
    );
  },
);
