import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/text_tracking.dart';
import '../../../../core/widgets/word_fit.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';
import '../texts/server_address_texts_lookup.dart';
import 'server_address_form.dart';
import 'settings_palette.dart';

class ServerAddressCard extends StatefulWidget {
  const ServerAddressCard({super.key});

  @override
  State<ServerAddressCard> createState() => _ServerAddressCardState();
}

class _ServerAddressCardState extends State<ServerAddressCard> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: context.read<SettingsCubit>().state.serverAddress,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = serverAddressTextsFor(
      Localizations.localeOf(context).languageCode,
    );
    final palette = SettingsPalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    return BlocConsumer<SettingsCubit, SettingsState>(
      listenWhen: (a, b) => a.serverAddress != b.serverAddress,
      listener: (context, state) {
        if (_controller.text != state.serverAddress) {
          _controller.text = state.serverAddress;
        }
      },
      builder: (context, state) => Padding(
        padding: const EdgeInsetsDirectional.only(
          bottom: SettingsPalette.sectionGap,
        ),
        child: FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: SettingsPalette.sectionLabelPadding,
                child: Semantics(
                  header: true,
                  child: WholeWordText(
                    texts.sectionTitle,
                    style: textTheme.labelLarge?.copyWith(
                      color: palette.sectionLabel,
                      letterSpacing: letterTrackingOf(
                        context,
                        SettingsPalette.sectionTracking,
                      ),
                    ),
                  ),
                ),
              ),
              ServerAddressForm(
                controller: _controller,
                state: state,
                texts: texts,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
