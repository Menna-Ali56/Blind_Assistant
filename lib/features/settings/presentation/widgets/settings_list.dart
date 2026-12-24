import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/app_destination.dart';
import '../../../../core/theme/text_tracking.dart';
import '../../../../core/widgets/word_fit.dart';
import '../../domain/entities/app_settings.dart';
import '../cubit/settings_cubit.dart';
import '../settings_strings.dart';
import 'server_address_card.dart';
import 'settings_dev_tools_section.dart';
import 'settings_palette.dart';
import 'settings_preference_sections.dart';
import 'settings_privacy_section.dart';

class SettingsList extends StatelessWidget {
  const SettingsList({
    super.key,
    required this.strings,
    required this.settings,
    this.showDevTools = kDebugMode,
  });

  final SettingsStrings strings;
  final AppSettings settings;
  final bool showDevTools;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final palette = SettingsPalette.of(context);
    final text = Theme.of(context).textTheme;
    final canPop = Navigator.of(context).canPop();
    final showBack = canPop || cubit.state.serverAddress.isNotEmpty;

    return ListView(
      padding: SettingsPalette.pagePadding,
      children: [
        if (showBack) _backButton(context, palette, canPop),
        WholeWordText(
          strings.eyebrow,
          style: text.labelLarge?.copyWith(
            color: palette.accentDark,
            fontWeight: FontWeight.w700,
            letterSpacing: letterTrackingOf(
              context,
              SettingsPalette.eyebrowTracking,
            ),
          ),
        ),
        const SizedBox(height: SettingsPalette.tinyGap),
        Semantics(
          header: true,
          child: WholeWordText(
            strings.title,
            style: text.headlineMedium?.copyWith(
              color: palette.title,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: SettingsPalette.sectionGap),
        const ServerAddressCard(),
        SettingsPreferenceSections(strings: strings, settings: settings),
        SettingsPrivacySection(strings: strings),
        if (showDevTools) SettingsDevToolsSection(strings: strings),
      ],
    );
  }

  Widget _backButton(
    BuildContext context,
    SettingsPalette palette,
    bool canPop,
  ) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: IconButton(
        tooltip: strings.goBack,
        icon: Icon(Icons.arrow_back, color: palette.title),
        onPressed: () {
          if (canPop) {
            Navigator.of(context).maybePop();
          } else {
            GoRouter.maybeOf(context)?.go(AppDestination.initial.path);
          }
        },
      ),
    );
  }
}
