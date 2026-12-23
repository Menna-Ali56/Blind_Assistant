import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/accessibility/semantics_extension.dart';
import '../../../../core/constants/app_dimens.dart';

import '../cubit/server_address_feedback.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';
import '../texts/server_address_texts.dart';
import 'server_address_buttons.dart';
import 'settings_palette.dart';

class ServerAddressForm extends StatelessWidget {
  const ServerAddressForm({
    super.key,
    required this.controller,
    required this.state,
    required this.texts,
  });

  final TextEditingController controller;
  final SettingsState state;
  final ServerAddressTexts texts;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final palette = SettingsPalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    final feedback = state.serverFeedback;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(SettingsPalette.cardRadius),
      ),
      child: Padding(
        padding: SettingsPalette.rowPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              texts.rowTitle,
              style: textTheme.titleMedium?.copyWith(
                color: palette.title,
                fontWeight: FontWeight.w600,
              ),
            ).decorative(),
            const SizedBox(height: SettingsPalette.smallGap),
            Semantics(
              label: texts.fieldLabel,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                onSubmitted: cubit.saveServerAddress,
                decoration: InputDecoration(
                  hintText: texts.fieldHint,
                  hintMaxLines: AppDimens.hintLines,
                ),
              ),
            ),
            const SizedBox(height: SettingsPalette.smallGap),
            ServerAddressButtons(
              testing: state.testingServer,
              texts: texts,
              onSave: () => cubit.saveServerAddress(controller.text),
              onTest: () => cubit.testServerAddress(controller.text),
            ),
            if (feedback != null) ...[
              const SizedBox(height: SettingsPalette.smallGap),
              Semantics(
                liveRegion: true,
                child: Text(
                  _message(feedback),
                  style: textTheme.bodyMedium?.copyWith(
                    color: feedback.isError
                        ? palette.danger
                        : palette.accentDark,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _message(ServerAddressFeedback feedback) => switch (feedback.kind) {
    ServerFeedbackKind.saved => texts.savedMessage,
    ServerFeedbackKind.invalid => texts.invalidMessage,
    ServerFeedbackKind.insecure => texts.insecureMessage,
    ServerFeedbackKind.testOk => texts.testSuccessMessage,
    ServerFeedbackKind.testFailed => texts.testFailedMessage,
  };
}
