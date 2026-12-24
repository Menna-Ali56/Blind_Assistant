import 'package:flutter/material.dart';

import '../../../core/constants/app_dimens.dart';
import '../../../core/inference/currency_result.dart';
import '../../../core/widgets/screen_scaffold.dart';
import '../../../core/widgets/screen_with_actions.dart';
import '../../../core/widgets/word_fit.dart';
import '../../camera_capture/presentation/widgets/camera_action_button.dart';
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
    return ScreenScaffold(
      title: texts.title,
      child: Padding(
        padding: AppDimens.pagePadding,
        child: ScreenWithActions(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              WholeWordText(
                currencyAmountText(texts, result),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: AppDimens.itemGap),
              Text(
                texts.estimateNote,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
          actions: [
            CameraActionButton(label: texts.scanAgain, onTap: onScanAgain),
            CameraActionButton(
              label: texts.close,
              onTap: onClose,
              primary: false,
            ),
          ],
        ),
      ),
    );
  }
}
