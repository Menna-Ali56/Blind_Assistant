import 'package:flutter/material.dart';

import '../../../core/constants/app_dimens.dart';
import '../../../core/inference/currency_result.dart';
import '../../../core/widgets/screen_scaffold.dart';
import '../flow/texts/currency_flow_texts_lookup.dart';

class CurrencyResultPage extends StatelessWidget {
  const CurrencyResultPage({
    super.key,
    required this.result,
    required this.onScanAgain,
    required this.onClose,
  });

  final CurrencyResult result;
  final VoidCallback onScanAgain;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final texts = currencyFlowTextsFor(
      Localizations.localeOf(context).languageCode,
    );
    const buttonSize = Size.fromHeight(AppDimens.buttonHeight);
    return ScreenScaffold(
      title: texts.title,
      child: Padding(
        padding: AppDimens.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Center(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    currencyAmountText(texts, result),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: buttonSize),
              onPressed: onScanAgain,
              child: Text(texts.scanAgain),
            ),
            const SizedBox(height: AppDimens.itemGap),
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: buttonSize),
              onPressed: onClose,
              child: Text(texts.close),
            ),
          ],
        ),
      ),
    );
  }
}
