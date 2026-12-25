import 'dart:isolate';
import 'dart:typed_data';

import '../../camera/domain/entities/camera_frame.dart';
import '../domain/entities/detected_object.dart';
import '../domain/entities/detector_limits.dart';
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
  DetectorLimits get limits => DetectorSettings.limits;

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
  Future<List<DetectedObject>> detect(Uint8List photo) =>
      _run((model) => detectWith(model, photo));

  @override
  Future<List<DetectedObject>> detectFrame(CameraFrame frame) =>
      _run((model) => detectFrameWith(model, frame));

  Future<List<DetectedObject>> _run(
    List<DetectedObject> Function(OrtModel model) work,
  ) async {
    final model = _model;
    if (model == null) throw StateError('detector is not loaded');
    final job = Isolate.run(() => work(model));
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

List<DetectedObject> detectWith(OrtModel model, Uint8List photo) =>
    _detectTensor(model, frameTensor(photo));

List<DetectedObject> detectFrameWith(OrtModel model, CameraFrame frame) =>
    _detectTensor(model, frameToTensor(frame));

List<DetectedObject> _detectTensor(OrtModel model, Float32List? tensor) {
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
