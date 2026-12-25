import '../../navigation/contracts/navigation_controller.dart';
import '../../navigation/navigation_route.dart';
import '../../walking_route/walking_route_route.dart';
import 'guidance_command_ids.dart';

typedef GuidanceAction =
    bool Function(NavigationController navigation, Map<String, String> slots);

class GuidanceCommandRule {
  const GuidanceCommandRule({
    required this.id,
    required this.allowed,
    required this.act,
    this.opens,
  });

  final String id;
  final Set<NavigationStatus> allowed;

  /// Returns false when the request itself could not be met
  final GuidanceAction act;

  /// The screen to open when none of them is open
  final String? opens;
}

bool _do(void Function() action) {
  action();
  return true;
}

const Set<NavigationStatus> _startable = {
  NavigationStatus.idle,
  NavigationStatus.arrived,
};

const Set<NavigationStatus> _cancellable = {
  NavigationStatus.loading,
  NavigationStatus.selecting,
  NavigationStatus.awaitingStart,
  NavigationStatus.guiding,
  NavigationStatus.failed,
};

/// The walking screen is already open or another trip is running
const Set<NavigationStatus> _walkable = {NavigationStatus.idle};

/// Each command and the navigation states where it makes sense
final List<GuidanceCommandRule> guidanceCommandRules = [
  GuidanceCommandRule(
    id: GuidanceCommandIds.start,
    allowed: _startable,
    opens: navigationPath,
    act: (navigation, _) => _do(navigation.start),
  ),
  GuidanceCommandRule(
    id: GuidanceCommandIds.openFromAssistant,
    allowed: _startable,
    opens: navigationPath,
    act: (navigation, _) => _do(navigation.start),
  ),
  GuidanceCommandRule(
    id: GuidanceCommandIds.walk,
    allowed: _walkable,
    opens: walkingRoutePath,
    act: (navigation, _) => _do(navigation.start),
  ),
  GuidanceCommandRule(
    id: GuidanceCommandIds.next,
    allowed: const {NavigationStatus.guiding},
    act: (navigation, _) => _do(navigation.next),
  ),
  GuidanceCommandRule(
    id: GuidanceCommandIds.previous,
    allowed: const {NavigationStatus.guiding},
    act: (navigation, _) => _do(navigation.previous),
  ),
  GuidanceCommandRule(
    id: GuidanceCommandIds.repeat,
    allowed: const {NavigationStatus.guiding},
    act: (navigation, _) => _do(navigation.repeat),
  ),
  GuidanceCommandRule(
    id: GuidanceCommandIds.scan,
    allowed: const {NavigationStatus.awaitingStart},
    act: (navigation, _) => _do(navigation.scan),
  ),
  GuidanceCommandRule(
    id: GuidanceCommandIds.pick,
    allowed: const {NavigationStatus.selecting},
    act: (navigation, slots) {
      final number = int.tryParse(slots[GuidanceCommandSlots.number] ?? '');
      return number != null && navigation.pickDestination(number);
    },
  ),
  GuidanceCommandRule(
    id: GuidanceCommandIds.change,
    allowed: const {NavigationStatus.awaitingStart},
    act: (navigation, _) => _do(navigation.changeDestination),
  ),
  GuidanceCommandRule(
    id: GuidanceCommandIds.retry,
    allowed: const {NavigationStatus.failed},
    act: (navigation, _) => _do(navigation.retry),
  ),
  GuidanceCommandRule(
    id: GuidanceCommandIds.cancel,
    allowed: _cancellable,
    act: (navigation, _) => _do(navigation.cancel),
  ),
];
