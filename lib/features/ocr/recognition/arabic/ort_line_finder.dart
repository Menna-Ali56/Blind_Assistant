import 'dart:isolate';

import 'package:image/image.dart' as img;

import '../../../../core/errors/handlers/error_logger.dart';
import '../../../../core/models/bundled/verified_model_file.dart';
import '../../../object_detection/data/ort/ort_model.dart';
import 'line_detection_settings.dart';
import 'line_order.dart';
import 'ocr_model_opener.dart';
import 'page_tensor.dart';
import 'text_line_finder.dart';
import 'text_map.dart';

/// Finds lines with the detection model
///
/// A missing, changed or broken model leaves the work to [_simple]
class OrtLineFinder implements TextLineFinder {
  OrtLineFinder({
    required this._modelFile,
    required this._simple,
    this._open = openOcrModel,
    this._logger = const ErrorLogger(),
  });

  final VerifiedModelFile _modelFile;
  final TextLineFinder _simple;
  final ModelOpener _open;
  final ErrorLogger _logger;
  OrtModel? _model;

  @override
  Future<List<LineBox>> find(img.Image page) async {
    try {
      final model = _model ??= await _load();
      if (model != null) return await detect(model, page);
    } catch (error, stackTrace) {
      const context = LineDetectionSettings.logContext;
      _logger.log(error, stackTrace, context: context);
    }
    return _simple.find(page);
  }

  Future<OrtModel?> _load() async {
    final path = await _modelFile.readyPath();
    return path == null ? null : _open(path);
  }

  Future<List<LineBox>> detect(OrtModel model, img.Image page) =>
      Isolate.run(() {
        final names = model.firstNames();
        final tensor = pageTensor(page);
        final outputs = model.run(
          input: names.input,
          data: tensor.data,
          shape: tensor.shape,
          outputs: [names.output],
        );
        return inReadingOrder(
          linesInMap(
            outputs[names.output]!,
            width: tensor.width,
            height: tensor.height,
            pageWidth: page.width,
            pageHeight: page.height,
          ),
        );
      });

  @override
  Future<void> close() async {
    _model?.close();
    _model = null;
    await _simple.close();
  }
}
