import 'package:baseer/core/auth/logout.dart';
import 'package:baseer/core/di/injector.dart';
import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/network/server_address.dart';
import 'package:baseer/core/network/server_health_client.dart';
import 'package:baseer/features/camera/domain/entities/captured_image.dart';
import 'package:baseer/features/consent/consent.dart';
import 'package:baseer/features/consent/domain/repositories/consent_remote.dart';
import 'package:baseer/features/currency/contracts/currency_recognizer.dart';
import 'package:baseer/features/navigation/data/processors/navigation_cloud_processor.dart';
import 'package:baseer/features/ocr/contracts/ocr_recognizer.dart';
import 'package:baseer/features/scene_description/contracts/scene_describer.dart';
import 'package:baseer/features/settings/data/remote/backend_deletion_remote.dart';
import 'package:baseer/features/settings/domain/repositories/account_deletion_remote.dart';
import 'package:baseer/features/settings/domain/repositories/preferences_remote.dart';
import 'package:baseer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'online_app.dart';

/// Every service of the contract answers the real code of the app
void main() {
  final photo = CapturedImage(
    bytes: img.encodeJpg(img.Image(width: 64, height: 48)),
    capturedAt: DateTime(2026),
  );

  T data<T>(Result<T> result) => result.fold(
    onSuccess: (value) => value,
    onFailure: (failure) => fail(failure.code),
  );

  Future<void> online(
    WidgetTester tester,
    Future<void> Function(OnlineApp app) use,
  ) async {
    final app = await OnlineApp.start(tester);
    await app.run(tester, () => use(app));
    await app.stop(tester);
  }

  testWidgets('address, session, consent, settings and logout', (tester) async {
    await online(tester, (app) async {
      final address = sl<ServerAddress>().current;
      data(await sl<ServerHealthClient>().check(address));
      data(await sl<ConsentRemote>().save(sl<ConsentCubit>().state.record));
      data(
        await sl<PreferencesRemote>().save(sl<SettingsCubit>().state.settings),
      );
      app.server.isSessionOver = true;
      data(
        await sl<PreferencesRemote>().save(sl<SettingsCubit>().state.settings),
      );
      data(await sl<Logout>()());
      expectSync(
        app.server.asked,
        containsAll([
          'GET /health',
          'POST /auth/guest',
          'PUT /users/me/consents',
          'PUT /users/me/preferences',
          'POST /auth/refresh',
          'POST /auth/logout',
        ]),
      );
    });
  });

  testWidgets('describe, currency and reading', (tester) async {
    await online(tester, (app) async {
      final scene = data(await sl<SceneDescriber>().describe(photo));
      expectSync(scene.description, isNotEmpty);
      final note = data(
        await sl<CurrencyRecognizer>().recognize(
          photo,
          lane: ExecutionLane.cloud,
        ),
      );
      expectSync(note.denomination, 50);
      final page = await sl<OcrRecognizer>().recognize(
        photo,
        lane: ExecutionLane.cloud,
      );
      expectSync(page.blocks, isNotEmpty);
      expectSync(app.server.asked.where((item) => item.contains('/tasks/')), [
        'GET /tasks/task-1',
        'GET /tasks/task-1',
      ]);
    });
  });

  testWidgets('places and routes inside a building', (tester) async {
    await online(tester, (app) async {
      final navigation = sl<NavigationCloudProcessor>();
      final places = data(await navigation.destinations());
      final route = data(
        await navigation.calculateRoute(
          currentQrCode: 'main-gate',
          destinationId: places.first.id,
        ),
      );
      expectSync(route.voiceInstructions, isNotEmpty);
    });
  });

  testWidgets('deleting the data on the server', (tester) async {
    await online(tester, (app) async {
      final remote = sl<AccountDeletionRemote>() as BackendDeletionRemote;
      data(await remote.request());
      expectSync(data(await remote.pollFinalStatus()).isCompleted, isTrue);
    });
  });
}
