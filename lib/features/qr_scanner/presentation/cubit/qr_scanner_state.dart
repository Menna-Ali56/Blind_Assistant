import 'package:equatable/equatable.dart';

import '../../domain/entities/qr_location.dart';
import 'qr_scan_stage.dart';

class QrScannerState extends Equatable {
  const QrScannerState({this.stage = QrScanStage.idle, this.location});

  final QrScanStage stage;
  final QrLocation? location;

  @override
  List<Object?> get props => [stage, location];
}
