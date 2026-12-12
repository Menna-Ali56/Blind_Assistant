import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injector.dart';
import 'data/disclaimer_settings.dart';
import 'domain/repositories/mobility_gate.dart';
import 'presentation/cubit/disclaimer_cubit.dart';
import 'presentation/pages/cane_disclaimer_page.dart';

GoRoute caneDisclaimerRoute() => GoRoute(
  path: DisclaimerSettings.path,
  builder: (context, state) => BlocProvider<DisclaimerCubit>.value(
    value: sl<DisclaimerCubit>(),
    child: CaneDisclaimerPage(
      returnPath: _safeReturn(
        state.uri.queryParameters[DisclaimerSettings.fromParam],
      ),
    ),
  ),
);

/// Sends guarded paths to the disclaimer until the user accepts it
GoRouterRedirect caneDisclaimerRedirect(
  MobilityGate gate, {
  required Set<String> guardedPaths,
}) {
  return (context, state) async {
    final location = state.matchedLocation;
    if (!guardedPaths.contains(location)) return null;
    if (await gate.check()) return null;
    return Uri(
      path: DisclaimerSettings.path,
      queryParameters: {DisclaimerSettings.fromParam: location},
    ).toString();
  };
}

String? _safeReturn(String? path) {
  if (path == null || !path.startsWith('/')) return null;
  return path == DisclaimerSettings.path ? null : path;
}
