import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injector.dart';
import '../camera/domain/entities/captured_image.dart';
import 'domain/entities/camera_subject.dart';
import 'presentation/cubit/camera_capture_cubit.dart';
import 'presentation/pages/camera_capture_page.dart';

const String cameraCapturePath = '/camera';

GoRoute cameraCaptureRoute() => GoRoute(
  path: cameraCapturePath,
  builder: (context, state) => BlocProvider<CameraCaptureCubit>(
    create: (_) {
      final cubit = sl<CameraCaptureCubit>();
      if (state.extra case final CameraSubject subject) cubit.subject = subject;
      return cubit;
    },
    child: CameraCapturePage(
      onAccepted: (CapturedImage image) => context.pop(image),
    ),
  ),
);
