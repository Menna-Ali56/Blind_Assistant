import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/theme/text_tracking.dart';
import '../../../../core/widgets/word_fit.dart';
import 'settings_palette.dart';

class SettingsSectionCard extends StatelessWidget {
  const SettingsSectionCard({
    super.key,
    required this.label,
    required this.rows,
  });

  final String label;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final palette = SettingsPalette.of(context);
    final text = Theme.of(context).textTheme;
    final children = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      if (i > 0) {
        children.add(
          Divider(
            height: AppDimens.hairline,
            thickness: AppDimens.hairline,
            indent: AppDimens.itemGap,
            endIndent: AppDimens.itemGap,
            color: palette.divider,
          ),
        );
      }
      children.add(rows[i]);
    }
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        bottom: SettingsPalette.sectionGap,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: SettingsPalette.sectionLabelPadding,
            child: Semantics(
              header: true,
              child: WholeWordText(
                label,
                style: text.labelLarge?.copyWith(
                  color: palette.sectionLabel,
                  letterSpacing: letterTrackingOf(
                    context,
                    SettingsPalette.sectionTracking,
                  ),
                ),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(SettingsPalette.cardRadius),
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}
