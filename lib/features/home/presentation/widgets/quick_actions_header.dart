import 'package:flutter/material.dart';

import '../../../../core/accessibility/semantics_extension.dart';
import '../../../../core/theme/text_tracking.dart';
import '../constants/home_dimens.dart';
import '../texts/home_texts_lookup.dart';

class QuickActionsHeader extends StatelessWidget {
  const QuickActionsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final texts = homeTextsFor(Localizations.localeOf(context).languageCode);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          texts.quickActionsEyebrow,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: letterTrackingOf(
              context,
              HomeDimens.eyebrowTracking,
            ),
          ),
        ),
        const SizedBox(height: HomeDimens.tinyGap),
        Text(
          texts.quickActionsTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ).asHeader(),
      ],
    );
  }
}
