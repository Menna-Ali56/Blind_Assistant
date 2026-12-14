import 'package:equatable/equatable.dart';

import '../../../core/errors/failures/failure.dart';
import '../contracts/route_outcome.dart';
import '../domain/entities/navigation_destination.dart';
import '../domain/entities/navigation_route_result.dart';
import 'navigation_failure_stage.dart';

part 'navigation_guiding_states.dart';

sealed class NavigationState extends Equatable {
  const NavigationState();

  @override
  bool get stringify => true;

  @override
  List<Object?> get props => const [];
}

final class NavigationIdle extends NavigationState {
  const NavigationIdle();
}

final class NavigationLoadingDestinations extends NavigationState {
  const NavigationLoadingDestinations();
}

final class NavigationSelecting extends NavigationState {
  const NavigationSelecting({
    required this.destinations,
    required this.isFromCache,
  });

  final List<NavigationDestination> destinations;
  final bool isFromCache;

  @override
  List<Object?> get props => [destinations, isFromCache];
}

final class NavigationAwaitingStart extends NavigationState {
  const NavigationAwaitingStart({
    required this.destination,
    required this.destinations,
  });

  final NavigationDestination destination;
  final List<NavigationDestination> destinations;

  @override
  List<Object?> get props => [destination, destinations];
}

final class NavigationLoadingRoute extends NavigationState {
  const NavigationLoadingRoute({
    required this.destination,
    required this.qrCode,
    this.destinations = const [],
  });

  final NavigationDestination destination;
  final String qrCode;
  final List<NavigationDestination> destinations;

  @override
  List<Object?> get props => [destination, qrCode, destinations];
}
