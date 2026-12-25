import 'dart:isolate';

import '../../../object_detection/data/ort/ort_model.dart';
import 'arabic_ocr_settings.dart';

/// Opens a model that already passed its hash check
typedef ModelOpener = Future<OrtModel> Function(String path);

Future<OrtModel> openOcrModel(String path) =>
    Isolate.run(() => OrtModel.open(path, threads: ArabicOcrSettings.threads));
