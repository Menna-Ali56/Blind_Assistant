import 'package:flutter/material.dart';

import '../../../core/accessibility/semantics_extension.dart';
import '../../../core/constants/app_dimens.dart';
import '../../navigation/presentation/cubit/navigation_cubit.dart';
import 'texts/navigation_lab_texts.dart';

/// Action buttons for driving NavigationCubit from Navigation Lab
class NavigationLabControls extends StatelessWidget {
  const NavigationLabControls({
    required this.cubit,
    required this.texts,
    super.key,
  });

  final NavigationCubit cubit;
  final NavigationLabTexts texts;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppDimens.itemGap,
    runSpacing: AppDimens.itemGap,
    children: [
      _button(texts.startLabel, cubit.start),
      _button(texts.nextLabel, cubit.next),
      _button(texts.previousLabel, cubit.previous),
      _button(texts.repeatLabel, cubit.repeat),
      _button(texts.backLabel, cubit.back),
      _button(texts.retryLabel, cubit.retry),
      _button(texts.cancelLabel, cubit.cancel),
    ],
  );

  Widget _button(String label, VoidCallback onPressed) => ElevatedButton(
    onPressed: onPressed,
    child: Text(label),
  ).asButton(label: label, onTap: onPressed);
}
