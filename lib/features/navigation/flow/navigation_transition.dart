import 'package:equatable/equatable.dart';

import 'navigation_effect.dart';
import 'navigation_state.dart';

class NavigationTransition extends Equatable {
  const NavigationTransition(this.state, [this.effects = const []]);

  final NavigationState state;
  final List<NavigationEffect> effects;

  @override
  List<Object?> get props => [state, effects];
}
