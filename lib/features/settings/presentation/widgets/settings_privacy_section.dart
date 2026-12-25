import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/consent/consent_scope.dart';
import '../../../../core/navigation/app_destination.dart';
import '../../../consent/consent.dart';
import '../cubit/settings_cubit.dart';
import '../settings_strings.dart';
import 'delete_dialog.dart';
import 'setting_row.dart';
import 'settings_section_card.dart';

class SettingsPrivacySection extends StatelessWidget {
  const SettingsPrivacySection({super.key, required this.strings});

  static const Map<ConsentScope, IconData> _icons = {
    ConsentScope.imageUpload: Icons.photo_camera_outlined,
    ConsentScope.audioUpload: Icons.graphic_eq,
    ConsentScope.walkLocation: Icons.place_outlined,
  };

  final SettingsStrings strings;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final logoutRow = SettingRow(
      icon: Icons.logout,
      label: strings.logout,
      value: strings.logoutValue,
      semanticLabel: strings.rowLabel(strings.logout, strings.logoutValue),
      hint: strings.logoutHint,
      onTap: () => _logout(context, cubit),
    );
    final deleteRow = SettingRow(
      icon: Icons.delete_outline,
      label: strings.deleteData,
      value: strings.deleteValue,
      semanticLabel: strings.rowLabel(strings.deleteData, strings.deleteValue),
      hint: strings.deleteHint,
      onTap: () => _confirmDelete(context, cubit),
      destructive: true,
    );
    final consentCubit = _maybeConsentCubit(context);
    if (consentCubit == null) {
      return SettingsSectionCard(
        label: strings.sectionPrivacy,
        rows: [logoutRow, deleteRow],
      );
    }
    return BlocBuilder<ConsentCubit, ConsentState>(
      bloc: consentCubit,
      builder: (context, consentState) => SettingsSectionCard(
        label: strings.sectionPrivacy,
        rows: [
          for (final scope in consentState.asked)
            SettingRow(
              icon: _icons[scope]!,
              label: strings.consentLabel(scope),
              value: strings.allowed(consentState.allows(scope)),
              semanticLabel: strings.rowLabel(
                strings.consentLabel(scope),
                strings.allowed(consentState.allows(scope)),
              ),
              hint: strings.changeHint,
              onTap: () => consentCubit.toggle(scope),
              kind: SettingRowKind.toggle,
              isOn: consentState.allows(scope),
            ),
          logoutRow,
          deleteRow,
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context, SettingsCubit cubit) async {
    await cubit.logout();
    if (!context.mounted) return;
    GoRouter.maybeOf(context)?.go(AppDestination.initial.path);
  }

  Future<void> _confirmDelete(BuildContext context, SettingsCubit cubit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => DeleteDialog(strings: strings),
    );
    if (!(confirmed ?? false)) return;
    await cubit.deleteAllData();
    if (!context.mounted || !cubit.state.justDeleted) return;
    _maybeConsentCubit(context)?.reset();
  }

  ConsentCubit? _maybeConsentCubit(BuildContext context) {
    try {
      return BlocProvider.of<ConsentCubit>(context);
    } on ProviderNotFoundException {
      return null;
    }
  }
}
