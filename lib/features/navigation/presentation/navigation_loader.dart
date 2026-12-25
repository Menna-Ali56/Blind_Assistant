import '../../../core/errors/failures/failure.dart';
import '../../../core/errors/handlers/error_handler.dart';
import '../../../core/errors/supervisors/error_supervisor.dart';
import '../contracts/navigation_repository.dart';
import '../contracts/navigation_source.dart';
import '../../../core/errors/failures/connection_failure.dart';
import '../flow/navigation_effect.dart';
import '../flow/navigation_event.dart';
import '../flow/navigation_flow_settings.dart';
import '../flow/navigation_phrase.dart';
import 'navigation_voice.dart';

/// Loads navigation destinations and routes with stale load protection
class NavigationLoader {
  NavigationLoader({
    required this.repository,
    required this.voice,
    required this.supervisor,
    this.errors = const ErrorHandler(),
  });

  final NavigationRepository repository;
  final NavigationVoice voice;
  final ErrorSupervisor supervisor;
  final ErrorHandler errors;
  int _generation = 0;

  void invalidate() => _generation++;

  Future<void> loadDestinations(
    void Function(NavigationEvent event) dispatch,
  ) async {
    final token = ++_generation;
    try {
      final result = await repository.destinations();
      if (token != _generation) return;
      result.fold(
        onSuccess: (outcome) => dispatch(
          DestinationsLoaded(
            destinations: outcome.destinations,
            isFromCache: outcome.source == NavigationSource.cache,
          ),
        ),
        onFailure: (failure) => _handleFailure(
          failure,
          () => dispatch(DestinationsFailed(failure)),
        ),
      );
    } catch (error, stackTrace) {
      if (token != _generation) return;
      final failure = errors.handle(error, stackTrace);
      _handleFailure(failure, () => dispatch(DestinationsFailed(failure)));
    }
  }

  Future<void> loadRoute(
    String qrCode,
    String destinationId,
    void Function(NavigationEvent event) dispatch,
  ) async {
    final token = ++_generation;
    try {
      final result = await repository.route(
        qrCode: qrCode,
        destinationId: destinationId,
      );
      if (token != _generation) return;
      result.fold(
        onSuccess: (outcome) => dispatch(RouteLoaded(outcome)),
        onFailure: (failure) =>
            _handleFailure(failure, () => dispatch(RouteFailed(failure))),
      );
    } catch (error, stackTrace) {
      if (token != _generation) return;
      final failure = errors.handle(error, stackTrace);
      _handleFailure(failure, () => dispatch(RouteFailed(failure)));
    }
  }

  void _handleFailure(Failure failure, void Function() notify) {
    _announceFailure(failure);
    notify();
  }

  void _announceFailure(Failure failure) {
    if (isOfflineFailure(failure)) {
      voice.speak(const SpeakEffect(NavigationPhrase.noSavedRoute));
      return;
    }
    supervisor.reportFailure(
      failure,
      source: NavigationFlowSettings.logContext,
    );
  }
}
