import 'package:go_router/go_router.dart';

import '../../core/di/injected_cubit.dart';
import 'presentation/walking_route_cubit.dart';
import 'presentation/walking_route_page.dart';

const String walkingRoutePath = '/walking-route';

GoRoute walkingRouteRoute() => GoRoute(
  path: walkingRoutePath,
  builder: (context, state) =>
      const InjectedCubit<WalkingRouteCubit>(child: WalkingRoutePage()),
);
