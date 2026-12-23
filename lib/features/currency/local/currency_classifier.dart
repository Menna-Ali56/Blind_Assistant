import 'dart:isolate';
import 'dart:typed_data';

import '../../../core/inference/currency_result.dart';
import '../../../core/models/bundled/verified_model_file.dart';
import '../../object_detection/data/ort/ort_model.dart';
import 'currency_model_settings.dart';
import 'currency_scores.dart';
import 'currency_tensor.dart';

abstract interface class CurrencyClassifier {
  /// Gives false when the model file is missing or was changed
  Future<bool> load();

  /// Gives null when the photo can not be read
  Future<CurrencyResult?> classify(Uint8List photo);

  Future<void> close();
}

/// Loads and runs the note model away from the screen
class OrtCurrencyClassifier implements CurrencyClassifier {
  OrtCurrencyClassifier({required this._modelFile});

  final VerifiedModelFile _modelFile;
  Future<OrtModel?>? _model;

  @override
  Future<bool> load() async => await _open() != null;

  Future<OrtModel?> _open() async {
    final opening = _model ??= _start();
    try {
      final model = await opening;
      if (model == null) _model = null;
      return model;
    } catch (_) {
      _model = null;
      rethrow;
    }
  }

  Future<OrtModel?> _start() async {
    final path = await _modelFile.readyPath();
    if (path == null) return null;
    return Isolate.run(
      () => OrtModel.open(path, threads: CurrencyModelSettings.threads),
    );
  }

  @override
  Future<CurrencyResult?> classify(Uint8List photo) async {
    final model = await _open();
    if (model == null) throw StateError('currency model is not loaded');
    return Isolate.run(() => classifyNote(model, photo));
  }

  @override
  Future<void> close() async {
    final opening = _model;
    _model = null;
    (await opening)?.close();
  }
}

CurrencyResult? classifyNote(OrtModel model, Uint8List photo) {
  final tensor = currencyTensor(photo);
  if (tensor == null) return null;
  const size = CurrencyModelSettings.inputSize;
  final outputs = model.run(
    input: CurrencyModelSettings.inputName,
    data: tensor,
    shape: const [1, CurrencyModelSettings.channels, size, size],
    outputs: const [CurrencyModelSettings.outputName],
  );
  return currencyFromLogits(outputs[CurrencyModelSettings.outputName]!);
}
