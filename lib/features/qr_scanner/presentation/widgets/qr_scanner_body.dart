import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/accessibility/semantics_extension.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../camera_capture/presentation/widgets/camera_action_button.dart';
import '../../../camera_capture/presentation/widgets/camera_message_view.dart';
import '../../../camera_capture/presentation/widgets/camera_screen_layout.dart';
import '../cubit/qr_scan_stage.dart';
import '../cubit/qr_scanner_cubit.dart';
import '../cubit/qr_scanner_state.dart';

class QrScannerBody extends StatefulWidget {
  const QrScannerBody({super.key});

  @override
  State<QrScannerBody> createState() => _QrScannerBodyState();
}

class _QrScannerBodyState extends State<QrScannerBody> {
  @override
  void initState() {
    super.initState();
    context.read<QrScannerCubit>().start();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<QrScannerCubit, QrScannerState>(
        listenWhen: (previous, current) =>
            previous.stage != current.stage &&
            current.stage == QrScanStage.found,
        listener: (context, state) => context.pop(state.location?.code),
        builder: _view,
      );

  Widget _view(BuildContext context, QrScannerState state) {
    final cubit = context.read<QrScannerCubit>();
    final texts = cubit.texts;
    final stage = state.stage;
    final cancel = CameraActionButton(
      label: texts.cancelAction,
      primary: false,
      onTap: () => context.pop(),
    );
    if (stage == QrScanStage.scanning) {
      return CameraScreenLayout(
        content: ClipRRect(
          borderRadius: BorderRadius.circular(AppDimens.radius),
          child: cubit.session.buildPreview(context),
        ).asImage(texts.previewLabel),
        message: texts.spoken(stage),
        actions: [cancel],
      );
    }
    if (stage.canRestart) {
      return CameraMessageView(
        message: texts.spoken(stage),
        trailing: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CameraActionButton(label: texts.retryAction, onTap: cubit.start),
            const SizedBox(height: AppDimens.itemGap),
            cancel,
          ],
        ),
      );
    }
    return CameraMessageView(
      message: texts.spoken(stage),
      leading: const CircularProgressIndicator().decorative(),
    );
  }
}
