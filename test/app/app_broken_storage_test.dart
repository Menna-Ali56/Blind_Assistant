import 'package:baseer/core/errors/exceptions/storage_exception.dart';
import 'package:baseer/core/storage/secure_store.dart';
import 'package:baseer/features/permissions/permissions.dart';
import 'package:baseer/features/permissions/presentation/texts/permission_texts_ar.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

/// Behaves like a phone whose secure storage cannot be opened
class BrokenStore implements SecureStore {
  const BrokenStore();

  Never _fail() => throw const StorageException();

  @override
  Future<String?> read(String key) async => _fail();

  @override
  Future<void> write(String key, String value) async => _fail();

  @override
  Future<void> delete(String key) async => _fail();

  @override
  Future<void> deleteAll() async => _fail();
}

void main() {
  testWidgets('the app opens and asks when the phone storage is broken', (
    tester,
  ) async {
    final app = AppHarness(firstLaunch: true, storage: const BrokenStore());
    await app.start(tester);

    expect(find.text(arabicPermissionTexts.allowAction), findsOneWidget);
    for (var i = 0; i < PermissionKind.askedAtStart.length; i++) {
      await tester.tap(find.text(arabicPermissionTexts.notNowAction));
      await app.settle(tester);
    }
    expect(find.text(arabicPermissionTexts.title), findsNothing);
    expect(tester.takeException(), isNull);
    await app.stop(tester);
  });
}
