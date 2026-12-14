import 'package:flutter/material.dart';

import '../../../core/accessibility/semantics_extension.dart';
import '../../../core/constants/app_dimens.dart';
import 'texts/navigation_lab_texts.dart';

/// Full width start point code field and submit button for Navigation Lab
class NavigationLabQrInput extends StatelessWidget {
  const NavigationLabQrInput({
    required this.controller,
    required this.texts,
    required this.onSubmit,
    super.key,
  });

  final TextEditingController controller;
  final NavigationLabTexts texts;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        label: texts.qrFieldLabel,
        textField: true,
        child: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: texts.qrFieldLabel,
            border: const OutlineInputBorder(),
          ),
          onSubmitted: onSubmit,
        ),
      ),
      const SizedBox(height: AppDimens.itemGap),
      ElevatedButton(
        onPressed: () => onSubmit(controller.text),
        child: Text(texts.qrSubmitLabel),
      ).asButton(
        label: texts.qrSubmitLabel,
        onTap: () => onSubmit(controller.text),
      ),
    ],
  );
}
