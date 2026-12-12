import 'package:baseer/core/accessibility/screen_reader_status.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/storage/storage.dart';
import 'package:baseer/features/cane_disclaimer/cane_disclaimer.dart';
import 'package:baseer/features/cane_disclaimer/data/disclaimer_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/output/output_test_support.dart';

class _FixedScreenReader implements ScreenReaderStatus {
  const _FixedScreenReader({this.isActive = false});

  @override
  final bool isActive;
}

void main() {
  const english = 'en';
  final acceptedAt = DateTime.utc(2026, 12, 13);
  late InMemorySecureStore store;
  late RecordingOutputChannel channel;

  DisclaimerCubit makeCubit({
    int version = DisclaimerSettings.version,
    ScreenReaderStatus reader = const _FixedScreenReader(),
  }) => DisclaimerCubit(
    repository: DisclaimerRepositoryImpl(store),
    output: OutputCoordinator(channel),
    languageCode: () => english,
    screenReader: reader,
    version: version,
    now: () => acceptedAt,
  );

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  setUp(() {
    store = InMemorySecureStore();
    channel = RecordingOutputChannel();
  });

  test('gate is closed before the user accepts', () async {
    final cubit = makeCubit();
    expect(await cubit.check(), isFalse);
    expect(cubit.isOpen, isFalse);
  });

  test('accept opens the gate and survives a restart', () async {
    await makeCubit().accept();
    final restarted = makeCubit();
    expect(await restarted.check(), isTrue);
  });

  test('a new disclaimer version closes the gate again', () async {
    await makeCubit().accept();
    final updated = makeCubit(version: DisclaimerSettings.version + 1);
    expect(await updated.check(), isFalse);
  });

  test('reset closes the gate and clears storage', () async {
    final cubit = makeCubit();
    await cubit.accept();
    await cubit.reset();
    expect(cubit.isOpen, isFalse);
    expect(await store.read(DisclaimerSettings.storageKey), isNull);
  });

  test('announce speaks the notice only without a screen reader', () async {
    final cubit = makeCubit();
    cubit.announce();
    await settle();
    expect(channel.spoken, [cubit.texts.announcement]);

    channel.spoken.clear();
    makeCubit(reader: const _FixedScreenReader(isActive: true)).announce();
    await settle();
    expect(channel.spoken, isEmpty);
  });

  test('decline keeps the gate closed and says why', () async {
    final cubit = makeCubit();
    cubit.decline();
    await settle();
    expect(cubit.isOpen, isFalse);
    expect(channel.spoken, [cubit.texts.declinedMessage]);
  });
}
