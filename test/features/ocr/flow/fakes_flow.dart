import 'dart:async';
import 'dart:typed_data';

import 'package:baseer/core/errors/exceptions/permission_exception.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/features/camera/domain/entities/captured_image.dart';
import 'package:baseer/features/ocr/contracts/ocr_document.dart';
import 'package:baseer/features/ocr/contracts/ocr_recognizer.dart';
import 'package:baseer/features/ocr/domain/quality/quality_measurer.dart';
import 'package:baseer/features/ocr/domain/quality/quality_metrics.dart';
import 'package:baseer/features/ocr/flow/captured_image_source.dart';

final CapturedImage photo = CapturedImage(
  bytes: Uint8List.fromList([1, 2, 3]),
  capturedAt: DateTime(2026),
);

const OcrDocument readableDocument = OcrDocument(
  blocks: [
    OcrBlock(
      text: 'hello',
      language: 'en',
      box: OcrBox(left: 0, top: 0, width: 1, height: 1),
      order: 0,
    ),
  ],
);

const QualityMetrics sharp = QualityMetrics(sharpness: 500, brightness: 120);
const QualityMetrics blurry = QualityMetrics(sharpness: 10, brightness: 120);

class FakeSource implements CapturedImageSource {
  FakeSource(this._photos);

  final List<CapturedImage?> _photos;
  int captures = 0;

  @override
  Future<CapturedImage?> capture() async {
    captures++;
    return _photos.removeAt(0);
  }
}

class FakeRecognizer implements OcrRecognizer {
  FakeRecognizer(this._outcomes);

  final List<Object> _outcomes;
  final List<ExecutionLane> lanes = [];
  Completer<void>? hold;

  @override
  Future<OcrDocument> recognize(
    CapturedImage image, {
    required ExecutionLane lane,
  }) async {
    lanes.add(lane);
    await hold?.future;
    final next = _outcomes.removeAt(0);
    if (next is OcrDocument) return next;
    throw next;
  }
}

class FakeMeasurer implements QualityMeasurer {
  FakeMeasurer(this._metrics);

  final List<QualityMetrics> _metrics;

  @override
  Future<QualityMetrics> measure(
    Uint8List bytes, {
    required int longSide,
  }) async => _metrics.removeAt(0);
}

class FakeEnvironment implements ExecutionEnvironment {
  const FakeEnvironment({
    this.permissions = const {AppPermission.camera},
    this.online = true,
  });

  final Set<String> permissions;
  final bool online;

  @override
  Set<String> get grantedPermissions => permissions;

  @override
  bool get isOnline => online;

  @override
  bool hasCloudConsent(ExecutionFeature feature) => true;

  @override
  bool isLocalModelReady(ExecutionFeature feature) => false;
}
