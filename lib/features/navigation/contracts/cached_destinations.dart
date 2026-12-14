import 'package:equatable/equatable.dart';

import '../domain/entities/navigation_destination.dart';

class CachedDestinations extends Equatable {
  const CachedDestinations({required this.destinations, required this.savedAt});

  final List<NavigationDestination> destinations;
  final DateTime savedAt;

  @override
  List<Object?> get props => [destinations, savedAt];
}
