import 'package:equatable/equatable.dart';

import '../../contracts/cached_destinations.dart';
import '../../contracts/cached_route.dart';
import 'cache_settings.dart';

class CacheSnapshot extends Equatable {
  const CacheSnapshot({this.destinations, this.routes = const {}});

  static const CacheSnapshot empty = CacheSnapshot();

  final CachedDestinations? destinations;
  final Map<String, CachedRoute> routes;

  static String routeStorageKey({
    required String qrCode,
    required String destinationId,
  }) => '$qrCode${CacheSettings.keySeparator}$destinationId';

  @override
  List<Object?> get props => [destinations, routes];
}
