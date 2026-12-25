import 'dart:isolate';
import 'dart:typed_data';

import '../../../../core/models/bundled/bundled_model_specs.dart';
import '../../../../core/models/bundled/verified_model_file.dart';
import '../../../camera/domain/entities/camera_frame.dart';
import '../../domain/entities/detected_object.dart';
import '../../domain/entities/detector_limits.dart';
import '../../domain/repositories/object_detector.dart';
import '../detector_settings.dart';
import 'lite_decoder.dart';
import 'lite_input.dart';
import 'lite_runner.dart';
import 'lite_settings.dart';

/// The bundled small model with its known hash
class LiteModelFile extends VerifiedModelFile {
  LiteModelFile({
    super.folder = externalModelRoot,
    super.hasher,
    super.expectedHash = LiteSettings.modelSha256,
    super.beforeRead,
    super.updated,
  }) : super(
         subfolder: DetectorSettings.modelsFolder,
         fileName: LiteSettings.modelFile,
       );
}

/// Prepares the picture on a background isolate and runs the small model
class LiteObjectDetector implements ObjectDetector {
  LiteObjectDetector({
    required this._modelFile,
    this._runner = const ChannelLiteRunner(),
  });

  final LiteModelFile _modelFile;
  final LiteRunner _runner;
  bool _isOpen = false;

  @override
  DetectorLimits get limits => LiteSettings.limits;

  @override
  Future<bool> load() async {
    if (_isOpen) return true;
    final path = await _modelFile.readyPath();
    if (path == null) return false;
    await _runner.open(path);
    return _isOpen = true;
  }

  @override
  Future<List<DetectedObject>> detect(Uint8List photo) async =>
      _find(await Isolate.run(() => photoToBytes(photo)));

  @override
  Future<List<DetectedObject>> detectFrame(CameraFrame frame) async =>
      _find(await Isolate.run(() => frameToBytes(frame)));

  Future<List<DetectedObject>> _find(Uint8List? pixels) async {
    if (!_isOpen) throw StateError('detector is not loaded');
    if (pixels == null) return const [];
    return decodeCandidates(await _runner.run(pixels));
  }

  /// The Android side finishes the current picture before it closes
  @override
  Future<void> close() async {
    if (!_isOpen) return;
    _isOpen = false;
    await _runner.close();
  }
}
