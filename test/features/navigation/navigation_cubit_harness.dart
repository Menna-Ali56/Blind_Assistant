import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/errors/result/result.dart';
import 'package:baseer/core/errors/supervisors/error_supervisor.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/features/navigation/contracts/destinations_outcome.dart';
import 'package:baseer/features/navigation/contracts/navigation_repository.dart';
import 'package:baseer/features/navigation/contracts/route_outcome.dart';
import 'package:baseer/features/navigation/presentation/cubit/navigation_cubit.dart';
import 'package:baseer/features/navigation/presentation/navigation_effect_runner.dart';
import 'package:baseer/features/navigation/presentation/navigation_voice.dart';

import '../../core/output/output_test_support.dart';
import 'navigation_test_fixtures.dart';

/// Fake repository and recording coordinator for NavigationCubit tests
class FakeNavigationRepository implements NavigationRepository {
  Result<DestinationsOutcome> destinationsResult = ResultSuccess(
    NavigationTestFixtures.destinationsOutcome(),
  );
  Result<RouteOutcome> routeResult = ResultSuccess(
    NavigationTestFixtures.routeOutcome(),
  );

  @override
  Future<Result<DestinationsOutcome>> destinations({
    TaskCancelToken? cancel,
  }) async => destinationsResult;

  @override
  Future<Result<RouteOutcome>> route({
    required String qrCode,
    required String destinationId,
    TaskCancelToken? cancel,
  }) async => routeResult;
}

class RecordingOutputCoordinator extends OutputCoordinator {
  RecordingOutputCoordinator(super.channel);

  final List<OutputMessage> submitted = [];
  final List<String> cancelledOwners = [];

  @override
  void submit(OutputMessage message) {
    submitted.add(message);
    super.submit(message);
  }

  @override
  void cancelOwner(String ownerId) {
    cancelledOwners.add(ownerId);
    super.cancelOwner(ownerId);
  }
}

class NavigationCubitHarness {
  NavigationCubitHarness._({
    required this.channel,
    required this.repository,
    required this.supervisor,
    required this.coordinator,
    required this.cubit,
  });

  factory NavigationCubitHarness({String languageCode = AppLanguages.english}) {
    final channel = RecordingOutputChannel();
    final repository = FakeNavigationRepository();
    final supervisor = ErrorSupervisor();
    final coordinator = RecordingOutputCoordinator(channel);
    final cubit = NavigationCubit(
      runner: NavigationEffectRunner(
        repository: repository,
        voice: NavigationVoice(
          output: coordinator,
          languageCode: () => languageCode,
        ),
        supervisor: supervisor,
      ),
    );
    return NavigationCubitHarness._(
      channel: channel,
      repository: repository,
      supervisor: supervisor,
      coordinator: coordinator,
      cubit: cubit,
    );
  }

  final RecordingOutputChannel channel;
  final FakeNavigationRepository repository;
  final ErrorSupervisor supervisor;
  final RecordingOutputCoordinator coordinator;
  final NavigationCubit cubit;
}
