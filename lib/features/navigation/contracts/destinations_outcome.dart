import 'package:equatable/equatable.dart';

import '../domain/entities/navigation_destination.dart';
import 'navigation_source.dart';

class DestinationsOutcome extends Equatable {
  const DestinationsOutcome({required this.destinations, required this.source});

  final List<NavigationDestination> destinations;
  final NavigationSource source;

  @override
  bool get stringify => true;

  @override
  List<Object?> get props => [destinations, source];
}
