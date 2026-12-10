import 'package:go_router/go_router.dart';

import '../../core/di/injected_cubit.dart';
import 'presentation/cubit/live_detection_cubit.dart';
import 'presentation/pages/live_detection_page.dart';

const String liveDetectionPath = '/detection';

GoRoute liveDetectionRoute() => GoRoute(
  path: liveDetectionPath,
  builder: (context, state) =>
      const InjectedCubit<LiveDetectionCubit>(child: LiveDetectionPage()),
);
