import 'navigation_controller.dart';

/// The one place the voice assistant finds the navigation screen that is open
///
/// The screen attaches its controller while it lives, so a command said when
/// no screen is open gets [NavigationStatus.unavailable] and nothing else.
class ActiveNavigation implements NavigationController {
  NavigationController? _current;

  void attach(NavigationController controller) => _current = controller;

  void detach(NavigationController controller) {
    if (identical(_current, controller)) _current = null;
  }

  @override
  NavigationStatus get status =>
      _current?.status ?? NavigationStatus.unavailable;

  @override
  void start() => _current?.start();

  @override
  void next() => _current?.next();

  @override
  void previous() => _current?.previous();

  @override
  void repeat() => _current?.repeat();

  @override
  void scan() => _current?.scan();

  @override
  bool pickDestination(int number) =>
      _current?.pickDestination(number) ?? false;

  @override
  void changeDestination() => _current?.changeDestination();

  @override
  void retry() => _current?.retry();

  @override
  void cancel() => _current?.cancel();
}
