import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injector.dart';
import 'domain/entities/detection_purpose.dart';
import 'presentation/cubit/live_detection_cubit.dart';
import 'presentation/pages/live_detection_page.dart';

const String liveDetectionPath = '/detection';
const String obstacleWarningsPath = '/obstacles';

/// Every screen that guides a walking user, each one needs the cane notice
const Set<String> walkingPaths = {liveDetectionPath, obstacleWarningsPath};

GoRoute liveDetectionRoute() =>
    _detectionRoute(liveDetectionPath, DetectionPurpose.objects);

GoRoute obstacleWarningsRoute() =>
    _detectionRoute(obstacleWarningsPath, DetectionPurpose.obstacles);

GoRoute _detectionRoute(String path, DetectionPurpose purpose) => GoRoute(
  path: path,
  builder: (context, state) => BlocProvider<LiveDetectionCubit>(
    create: (_) => sl<LiveDetectionCubit>()..purpose = purpose,
    child: const LiveDetectionPage(),
  ),
);
