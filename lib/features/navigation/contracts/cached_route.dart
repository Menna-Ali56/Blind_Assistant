import 'package:equatable/equatable.dart';

import '../domain/entities/navigation_route_result.dart';

class CachedRoute extends Equatable {
  const CachedRoute({required this.route, required this.savedAt});

  final NavigationRouteResult route;
  final DateTime savedAt;

  @override
  List<Object?> get props => [route, savedAt];
}
