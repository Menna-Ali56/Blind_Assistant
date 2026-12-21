import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/screen_scaffold.dart';
import '../../../permissions/permissions.dart';
import '../cubit/qr_scanner_cubit.dart';
import '../widgets/qr_scanner_body.dart';

class QrScannerPage extends StatelessWidget {
  const QrScannerPage({super.key});

  @override
  Widget build(BuildContext context) => ScreenScaffold(
    title: context.read<QrScannerCubit>().texts.title,
    child: const PermissionGate(
      kind: PermissionKind.camera,
      child: QrScannerBody(),
    ),
  );
}
