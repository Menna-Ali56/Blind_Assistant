import 'package:baseer/core/consent/consent.dart';
import 'package:baseer/core/navigation/app_destination.dart';
import 'package:baseer/core/navigation/redirect_chain.dart';
import 'package:baseer/core/navigation/router_factory.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/storage/storage.dart';
import 'package:baseer/features/consent/consent.dart';
import 'package:baseer/features/consent/data/repositories/consent_repository_impl.dart';
import 'package:baseer/features/consent/presentation/pages/consent_flow_page.dart';
import 'package:baseer/features/permissions/permissions.dart';
import 'package:baseer/features/permissions/presentation/pages/permission_flow_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../permissions/permission_test_support.dart';

const String _homeMarker = 'home page';

ConsentCubit _makeConsent({
  ConsentRepositoryImpl? repository,
  bool openVoice = false,
}) {
  return ConsentCubit(
    repository: repository ?? ConsentRepositoryImpl(InMemorySecureStore()),
    granted: GrantedConsent(),
    output: OutputCoordinator(const SilentOutputChannel()),
    languageCode: () => 'en',
    openVoice: openVoice,
  );
}

Future<void> _pumpApp(
  WidgetTester tester,
  PermissionsCubit permissions,
  ConsentCubit consent,
) async {
  final router = buildRouter(
    (destination) => Text('$_homeMarker ${destination.name}'),
    extraRoutes: [permissionsRoute(), consentRoute()],
    redirect: chainRedirects([
      permissionsRedirect(permissions),
      consentRedirect(consent, skipPaths: const {permissionsPath}),
    ]),
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<PermissionsCubit>.value(value: permissions),
        BlocProvider<ConsentCubit>.value(value: consent),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'first launch navigates permissions, consent, home and no location',
    (tester) async {
      final permissions = PermissionsHarness();
      final consent = _makeConsent();
      addTearDown(permissions.cubit.close);
      addTearDown(consent.close);

      await _pumpApp(tester, permissions.cubit, consent);
      expect(find.byType(PermissionFlowPage), findsOneWidget);

      for (var i = 0; i < PermissionKind.askedAtStart.length; i++) {
        await tester.tap(find.text('Allow'));
        await tester.pumpAndSettle();
      }
      expect(find.byType(ConsentFlowPage), findsOneWidget);

      expect(find.textContaining('location'), findsNothing);
      expect(find.textContaining('audio'), findsNothing);
      await tester.tap(find.text('Allow'));
      await tester.pumpAndSettle();

      expect(
        find.text('$_homeMarker ${AppDestination.initial.name}'),
        findsOneWidget,
      );
      expect(consent.granted.allows(ConsentScope.imageUpload), isTrue);
      expect(consent.granted.allows(ConsentScope.audioUpload), isFalse);
    },
  );

  testWidgets('already consented launch skips straight to home', (
    tester,
  ) async {
    final permissions = PermissionsHarness();
    for (final kind in PermissionKind.values) {
      permissions.repository.current[kind] = AccessStatus.granted;
    }
    final repository = ConsentRepositoryImpl(InMemorySecureStore());
    await repository.save(
      const ConsentRecord(
        granted: {ConsentScope.imageUpload},
        policyVersion: ConsentPolicy.version,
      ),
    );
    final consent = _makeConsent(repository: repository);
    addTearDown(permissions.cubit.close);
    addTearDown(consent.close);

    await _pumpApp(tester, permissions.cubit, consent);

    expect(
      find.text('$_homeMarker ${AppDestination.initial.name}'),
      findsOneWidget,
    );
  });

  testWidgets('open voice questions ask only for the missing answer', (
    tester,
  ) async {
    final permissions = PermissionsHarness();
    for (final kind in PermissionKind.values) {
      permissions.repository.current[kind] = AccessStatus.granted;
    }
    final repository = ConsentRepositoryImpl(InMemorySecureStore());
    final before = _makeConsent(repository: repository);
    await before.load();
    await before.decide(ConsentScope.imageUpload, allowed: true);
    expect(before.needsDecision, isFalse);
    final after = _makeConsent(repository: repository, openVoice: true);
    addTearDown(permissions.cubit.close);
    addTearDown(before.close);
    addTearDown(after.close);

    await _pumpApp(tester, permissions.cubit, after);
    expect(find.text('Send audio to cloud'), findsOneWidget);
    await tester.tap(find.text('Allow'));
    await tester.pumpAndSettle();

    expect(
      find.text('$_homeMarker ${AppDestination.initial.name}'),
      findsOneWidget,
    );
    expect(after.granted.scopes, {
      ConsentScope.imageUpload,
      ConsentScope.audioUpload,
    });
  });

  test('an old audio choice counts only while audio is asked', () async {
    final store = InMemorySecureStore();
    await store.write(
      ConsentRepositoryImpl.storageKey,
      '{"policyVersion":"${ConsentPolicy.version}",'
      '"granted":["imageUpload","audioUpload"]}',
    );
    final repository = ConsentRepositoryImpl(store);
    for (final openVoice in [false, true]) {
      final consent = _makeConsent(
        repository: repository,
        openVoice: openVoice,
      );
      addTearDown(consent.close);
      expect(await consent.needsFlow(), isFalse);
      expect(consent.granted.allows(ConsentScope.audioUpload), openVoice);
    }
  });
}
