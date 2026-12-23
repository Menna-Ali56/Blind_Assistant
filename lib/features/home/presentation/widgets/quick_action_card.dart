import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/accessibility/semantics_extension.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/navigation/texts/destination_texts_lookup.dart';
import '../../../currency/flow/currency_flow.dart';
import '../../../navigation/navigation_route.dart';
import '../../../object_detection/object_detection_route.dart';
import '../../../scene_description/scene_description_route.dart';
import '../../../walking_route/walking_route_route.dart';
import '../../domain/entities/home_quick_action.dart';
import '../constants/home_dimens.dart';
import '../texts/home_texts_lookup.dart';
import 'home_palette.dart';

class QuickActionCard extends StatelessWidget {
  const QuickActionCard({super.key, required this.action});

  final HomeQuickAction action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tone = HomePalette.toneOf(action.tone, scheme);
    final language = Localizations.localeOf(context).languageCode;
    final texts = homeTextsFor(language);
    final text = texts.card(action.card);
    final subtitle = action.isReady ? text.subtitle : texts.notReady;
    void open() {
      final flow = action.flow;
      if (flow == null) {
        context.go(action.destination.path);
        return;
      }
      switch (flow) {
        case HomeFlow.currency:
          unawaited(sl<CurrencyFlow>().start());
        case HomeFlow.sceneDescription:
          unawaited(context.push<void>(sceneDescriptionPath));
        case HomeFlow.obstacles:
          unawaited(context.push<void>(obstacleWarningsPath));
        case HomeFlow.indoorNavigation:
          unawaited(context.push<void>(navigationPath));
        case HomeFlow.walkingRoute:
          unawaited(context.push<void>(walkingRoutePath));
      }
    }

    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppDimens.radius),
      child: InkWell(
        onTap: open,
        borderRadius: BorderRadius.circular(AppDimens.radius),
        child: Container(
          padding: HomeDimens.cardPadding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimens.radius),
            border: Border.all(
              color: scheme.outlineVariant,
              width: AppDimens.hairline,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: HomeDimens.cardIconBox,
                    height: HomeDimens.cardIconBox,
                    decoration: BoxDecoration(
                      color: tone.background,
                      borderRadius: BorderRadius.circular(
                        AppDimens.radiusSmall,
                      ),
                    ),
                    child: Icon(
                      action.icon,
                      size: HomeDimens.iconSize,
                      color: tone.foreground,
                    ).decorative(),
                  ),
                  Icon(
                    Icons.arrow_forward,
                    size: HomeDimens.arrowSize,
                    color: scheme.onSurfaceVariant,
                  ).decorative(),
                ],
              ),
              const SizedBox(height: HomeDimens.cardTitleTopGap),
              Text(
                text.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: HomeDimens.cardTitleSize,
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: HomeDimens.smallGap),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: HomeDimens.cardSubtitleSize,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    ).asButton(
      label: '${text.title}. $subtitle',
      hint: text.hint ?? destinationTextFor(action.destination, language).hint,
      onTap: open,
    );
  }
}
