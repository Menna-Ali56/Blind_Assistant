import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

import '../../../../core/models/bundled/verified_model_file.dart';
import '../../../object_detection/data/ort/ort_model.dart';
import 'arabic_ocr_settings.dart';
import 'line_characters.dart';
import 'line_tensor.dart';
import 'ocr_model_opener.dart';

abstract interface class LineReader {
  /// Gives false when the model file is missing or was changed
  Future<bool> load();

  Future<String> read(img.Image line);

  Future<void> close();
}

class OrtLineReader implements LineReader {
  OrtLineReader({
    required this._modelFile,
    this._open = openOcrModel,
    AssetBundle? assets,
  }) : _assets = assets ?? rootBundle;

  final VerifiedModelFile _modelFile;
  final ModelOpener _open;
  final AssetBundle _assets;
  OrtModel? _model;
  LineCharacters? _characters;

  @override
  Future<bool> load() async {
    if (_model != null) return true;
    final path = await _modelFile.readyPath();
    if (path == null) return false;
    _characters ??= LineCharacters(
      await _assets.loadString(ArabicOcrSettings.charactersAsset),
    );
    _model = await _open(path);
    return true;
  }

  @override
  Future<String> read(img.Image line) {
    final model = _model;
    final characters = _characters;
    if (model == null || characters == null) {
      throw StateError('line reader is not loaded');
    }
    return Isolate.run(() {
      final names = model.firstNames();
      final tensor = lineTensor(line);
      final outputs = model.run(
        input: names.input,
        data: tensor.data,
        shape: tensor.shape,
        outputs: [names.output],
      );
      return characters.decode(outputs[names.output]!);
    });
  }

  @override
  Future<void> close() async {
    _model?.close();
    _model = null;
  }
}
