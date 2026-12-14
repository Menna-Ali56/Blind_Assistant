import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/errors/result/result.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/features/navigation/contracts/destinations_outcome.dart';
import 'package:baseer/features/navigation/contracts/navigation_repository.dart';
import 'package:baseer/features/navigation/contracts/route_outcome.dart';
import 'package:baseer/features/navigation/flow/navigation_state.dart';
import 'package:baseer/features/navigation/presentation/cubit/navigation_cubit.dart';
import 'package:baseer/features/navigation/presentation/navigation_effect_runner.dart';
import 'package:baseer/features/navigation/presentation/navigation_voice.dart';
import 'package:flutter_test/flutter_test.dart';

import 'navigation_cubit_harness.dart';

class _ThrowingRepo implements NavigationRepository {
  @override
  Future<Result<DestinationsOutcome>> destinations({TaskCancelToken? cancel}) =>
      Future.error(StateError('destinations boom'));

  @override
  Future<Result<RouteOutcome>> route({
    required String qrCode,
    required String destinationId,
    TaskCancelToken? cancel,
  }) => Future.error(StateError('route boom'));
}

void main() {
  test(
    'throwing repository dispatches failed and never hangs loading',
    () async {
      final harness = NavigationCubitHarness();
      final cubit = NavigationCubit(
        runner: NavigationEffectRunner(
          repository: _ThrowingRepo(),
          voice: NavigationVoice(
            output: harness.coordinator,
            languageCode: () => AppLanguages.english,
          ),
          supervisor: harness.supervisor,
        ),
      );
      addTearDown(() async {
        await cubit.close();
        await harness.cubit.close();
      });

      cubit.start();
      await pumpEventQueue();
      expect(cubit.state, isA<NavigationFailed>());
    },
  );
}
