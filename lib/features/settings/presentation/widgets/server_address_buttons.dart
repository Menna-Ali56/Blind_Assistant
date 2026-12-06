import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../texts/server_address_texts.dart';

class ServerAddressButtons extends StatelessWidget {
  const ServerAddressButtons({
    super.key,
    required this.testing,
    required this.texts,
    required this.onSave,
    required this.onTest,
  });

  final bool testing;
  final ServerAddressTexts texts;
  final VoidCallback onSave;
  final VoidCallback onTest;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            hint: texts.saveHint,
            child: FilledButton(
              onPressed: onSave,
              child: Text(texts.saveButton),
            ),
          ),
        ),
        const SizedBox(width: AppDimens.itemGap),
        Expanded(
          child: Semantics(
            button: true,
            hint: texts.testHint,
            child: OutlinedButton(
              onPressed: testing ? null : onTest,
              child: Text(testing ? texts.testingLabel : texts.testButton),
            ),
          ),
        ),
      ],
    );
  }
}
