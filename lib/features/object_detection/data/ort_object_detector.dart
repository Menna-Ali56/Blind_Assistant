import 'dart:isolate';
import 'dart:typed_data';

import '../domain/entities/detected_object.dart';
import '../domain/repositories/object_detector.dart';
import 'detection_decoder.dart';
import 'detector_model_file.dart';
import 'detector_settings.dart';
import 'frame_tensor.dart';
import 'ort/ort_model.dart';

/// Loads and runs the model on background isolates so the screen never waits
class OrtObjectDetector implements ObjectDetector {
  OrtObjectDetector({required this._modelFile});

  final DetectorModelFile _modelFile;
  OrtModel? _model;
  Future<List<DetectedObject>>? _busy;

  @override
  Future<bool> load() async {
    if (_model != null) return true;
    final path = await _modelFile.readyPath();
    if (path == null) return false;
    _model = await Isolate.run(
      () => OrtModel.open(path, threads: DetectorSettings.threads),
    );
    return true;
  }

  @override
  Future<List<DetectedObject>> detect(Uint8List photo) async {
    final model = _model;
    if (model == null) throw StateError('detector is not loaded');
    final job = Isolate.run(() => detectWith(model, photo));
    _busy = job;
    try {
      return await job;
    } finally {
      if (identical(_busy, job)) _busy = null;
    }
  }

  @override
  Future<void> close() async {
    final model = _model;
    _model = null;
    try {
      await _busy;
    } catch (_) {}
    model?.close();
  }
}

List<DetectedObject> detectWith(OrtModel model, Uint8List photo) {
  final tensor = frameTensor(photo);
  if (tensor == null) return const [];
  const size = DetectorSettings.inputSize;
  final outputs = model.run(
    input: DetectorSettings.inputName,
    data: tensor,
    shape: const [1, DetectorSettings.channels, size, size],
    outputs: const [DetectorSettings.logitsName, DetectorSettings.boxesName],
  );
  return decodeDetections(
    logits: outputs[DetectorSettings.logitsName]!,
    boxes: outputs[DetectorSettings.boxesName]!,
  );
}
