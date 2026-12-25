import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/accessibility/semantics_extension.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/theme/text_tracking.dart';
import '../../../../core/widgets/word_fit.dart';
import '../../../settings/settings_route.dart';
import '../constants/home_dimens.dart';
import '../texts/home_texts_lookup.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, this.now});

  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final texts = homeTextsFor(Localizations.localeOf(context).languageCode);
    final current = now ?? DateTime.now();
    void openSettings() => context.push(settingsPath);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                texts.formatDate(current),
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
              WholeWordText(
                texts.greetingFor(current),
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ).asHeader(),
            ],
          ),
        ),
        const SizedBox(width: AppDimens.itemGap),
        Material(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppDimens.radiusSmall),
          child: InkWell(
            onTap: openSettings,
            borderRadius: BorderRadius.circular(AppDimens.radiusSmall),
            child: Container(
              width: HomeDimens.badgeSize,
              height: HomeDimens.badgeSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppDimens.radiusSmall),
                border: Border.all(
                  color: scheme.outlineVariant,
                  width: AppDimens.hairline,
                ),
              ),
              child: Icon(
                Icons.settings_outlined,
                color: scheme.onSurface,
                size: HomeDimens.iconSize,
              ).decorative(),
            ),
          ),
        ).asButton(
          label: texts.settingsLabel,
          hint: texts.settingsHint,
          onTap: openSettings,
        ),
      ],
    );
  }
}
