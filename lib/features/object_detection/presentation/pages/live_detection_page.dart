import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/screen_scaffold.dart';
import '../../../permissions/permissions.dart';
import '../cubit/live_detection_cubit.dart';
import '../widgets/live_detection_body.dart';

class LiveDetectionPage extends StatelessWidget {
  const LiveDetectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LiveDetectionCubit>();
    return ScreenScaffold(
      title: cubit.texts.titleOf(cubit.purpose),
      child: const PermissionGate(
        kind: PermissionKind.camera,
        child: LiveDetectionBody(),
      ),
    );
  }
}
