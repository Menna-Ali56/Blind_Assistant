import 'package:go_router/go_router.dart';

import '../../core/di/injected_cubit.dart';
import 'presentation/cubit/qr_scanner_cubit.dart';
import 'presentation/pages/qr_scanner_page.dart';

const String qrScannerPath = '/qr-scanner';

/// Push it and wait for the code: `await context.push<String>(qrScannerPath)`
/// gives the scanned code or null when the person cancelled
GoRoute qrScannerRoute() => GoRoute(
  path: qrScannerPath,
  builder: (context, state) =>
      const InjectedCubit<QrScannerCubit>(child: QrScannerPage()),
);
