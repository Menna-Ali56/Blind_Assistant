import 'package:baseer/features/navigation/contracts/destinations_outcome.dart';
import 'package:baseer/features/navigation/contracts/navigation_source.dart';
import 'package:baseer/features/navigation/contracts/route_outcome.dart';
import 'package:baseer/features/navigation/domain/entities/navigation_destination.dart';
import 'package:baseer/features/navigation/domain/entities/navigation_route_result.dart';

import '../../core/network/contract_files.dart';

/// Shared fixture loader and constants for navigation tests
class NavigationTestFixtures {
  const NavigationTestFixtures._();

  static const String sampleQrCode = 'qr_entrance';
  static const String secondQrCode = 'qr_lobby';
  static const String thirdQrCode = 'qr_hall';
  static final DateTime baseTime = DateTime.utc(2026, 6, 10, 12);
  static final DateTime staleTime = DateTime.utc(2026, 5, 1, 12);

  static List<NavigationDestination> destinations() {
    final json = readNamedFixture('success', 'navigation_destinations');
    final list = json['data'] as List<Object?>;
    return list
        .cast<Map<String, Object?>>()
        .map(NavigationDestination.fromJson)
        .toList();
  }

  static NavigationRouteResult route() {
    final json = readNamedFixture('success', 'navigation_route');
    return NavigationRouteResult.fromJson(json['data'] as Map<String, Object?>);
  }

  static DestinationsOutcome destinationsOutcome({
    NavigationSource source = NavigationSource.cloud,
  }) => DestinationsOutcome(destinations: destinations(), source: source);

  static RouteOutcome routeOutcome({
    NavigationSource source = NavigationSource.cloud,
    DateTime? savedAt,
    bool isStale = false,
    NavigationRouteResult? customRoute,
  }) => RouteOutcome(
    route: customRoute ?? route(),
    source: source,
    savedAt: savedAt ?? baseTime,
    isStale: isStale,
  );
}
