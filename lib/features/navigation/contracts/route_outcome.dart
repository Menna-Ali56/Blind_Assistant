import 'package:equatable/equatable.dart';

import '../domain/entities/navigation_route_result.dart';
import 'navigation_source.dart';

class RouteOutcome extends Equatable {
  const RouteOutcome({
    required this.route,
    required this.source,
    required this.savedAt,
    required this.isStale,
  });

  final NavigationRouteResult route;
  final NavigationSource source;
  final DateTime savedAt;
  final bool isStale;

  @override
  bool get stringify => true;

  @override
  List<Object?> get props => [route, source, savedAt, isStale];
}
