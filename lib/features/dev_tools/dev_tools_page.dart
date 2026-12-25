import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/accessibility/semantics_extension.dart';
import '../../core/constants/app_dimens.dart';
import '../../core/di/injector.dart';
import '../../core/widgets/screen_scaffold.dart';
import '../currency/flow/currency_flow.dart';
import '../scene_description/scene_description_route.dart';
import 'dev_tools_constants.dart';
import 'texts/dev_tools_texts_lookup.dart';

class DevToolsPage extends StatelessWidget {
  const DevToolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final texts = devToolsTextsFor(lang);
    return ScreenScaffold(
      title: texts.title,
      child: ListView(
        padding: AppDimens.pagePadding,
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.image_search),
              title: Text(texts.sceneTitle),
              onTap: () => context.push(sceneDescriptionPath),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.payments),
              title: Text(texts.currencyTitle),
              onTap: () => sl<CurrencyFlow>().start(),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.download),
              title: Text(texts.modelsTitle),
              onTap: () => context.push(DevToolsConstants.modelsPath),
            ),
          ),
          Card(
            child:
                ListTile(
                  minVerticalPadding: AppDimens.itemGap,
                  leading: const Icon(Icons.graphic_eq),
                  title: Text(texts.voiceLabTitle),
                  subtitle: Text(texts.voiceLabSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(DevToolsConstants.voiceLabPath),
                ).asButton(
                  label: texts.voiceLabTitle,
                  hint: texts.voiceLabHint,
                  onTap: () => context.push(DevToolsConstants.voiceLabPath),
                ),
          ),
          Card(
            child:
                ListTile(
                  minVerticalPadding: AppDimens.itemGap,
                  leading: const Icon(Icons.alt_route),
                  title: Text(texts.navigationLabTitle),
                  subtitle: Text(texts.navigationLabSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      context.push(DevToolsConstants.navigationLabPath),
                ).asButton(
                  label: texts.navigationLabTitle,
                  hint: texts.navigationLabHint,
                  onTap: () =>
                      context.push(DevToolsConstants.navigationLabPath),
                ),
          ),
        ],
      ),
    );
  }
}
