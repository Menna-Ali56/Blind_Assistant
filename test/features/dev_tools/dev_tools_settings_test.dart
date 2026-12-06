import 'package:baseer/core/consent/consent.dart';
import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/storage/in_memory_secure_store.dart';
import 'package:baseer/features/consent/consent.dart';
import 'package:baseer/features/consent/data/repositories/consent_repository_impl.dart';
import 'package:baseer/features/dev_tools/dev_tools_constants.dart';
import 'package:baseer/features/dev_tools/dev_tools_page.dart';
import 'package:baseer/features/dev_tools/texts/dev_tools_texts_en.dart';
import 'package:baseer/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:baseer/features/settings/domain/usecases/delete_user_data.dart';
import 'package:baseer/features/settings/domain/usecases/load_settings.dart';
import 'package:baseer/features/settings/domain/usecases/save_settings.dart';
import 'package:baseer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:baseer/features/settings/presentation/pages/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Future<void> _pumpSettings(
  WidgetTester tester, {
  required bool showDevTools,
}) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final repo = SettingsRepositoryImpl(InMemorySecureStore());
  final supervisor = ErrorSupervisor();
  final cubit = SettingsCubit(
    loadSettings: LoadSettings(repo),
    saveSettings: SaveSettings(repo),
    deleteUserData: DeleteUserData(repo),
    supervisor: supervisor,
  );
  final consent = ConsentCubit(
    repository: ConsentRepositoryImpl(InMemorySecureStore()),
    granted: GrantedConsent(),
    output: OutputCoordinator(const SilentOutputChannel()),
    languageCode: () => 'en',
  );
  addTearDown(() async {
    await cubit.close();
    await consent.close();
    await supervisor.dispose();
  });
  await cubit.load();
  await consent.load();

  await tester.pumpWidget(
    MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: cubit),
          BlocProvider.value(value: consent),
        ],
        child: SettingsPage(showDevTools: showDevTools),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('developer tools row in settings is hidden when disabled', (
    tester,
  ) async {
    await _pumpSettings(tester, showDevTools: false);
    expect(find.text(englishDevToolsTexts.settingsRowTitle), findsNothing);
  });

  testWidgets('developer tools row in settings is shown when enabled', (
    tester,
  ) async {
    await _pumpSettings(tester, showDevTools: true);
    expect(find.text(englishDevToolsTexts.settingsRowTitle), findsOneWidget);
  });

  testWidgets('DevToolsPage lists Voice lab and opens route', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const DevToolsPage()),
        GoRoute(
          path: DevToolsConstants.voiceLabPath,
          builder: (_, _) => const Scaffold(body: Text('voice lab route')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text(englishDevToolsTexts.title), findsOneWidget);
    expect(find.text(englishDevToolsTexts.voiceLabTitle), findsOneWidget);

    await tester.tap(find.text(englishDevToolsTexts.voiceLabTitle));
    await tester.pumpAndSettle();
    expect(find.text('voice lab route'), findsOneWidget);
  });
}
