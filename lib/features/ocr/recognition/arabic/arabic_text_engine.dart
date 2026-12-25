import 'dart:io';
import 'dart:isolate';

import 'package:image/image.dart' as img;

import '../../../../core/errors/exceptions/ocr_exception.dart';
import '../text_engine.dart';
import 'line_reader.dart';
import 'text_line_finder.dart';

/// Finds the lines of a page then reads them one by one
class ArabicTextEngine implements TextEngine {
  ArabicTextEngine({required this._finder, required this._reader});

  final TextLineFinder _finder;
  final LineReader _reader;

  Future<bool> load() => _reader.load();

  @override
  Future<RawText> read(String imagePath) async {
    final page = await Isolate.run(() async {
      final decoded = img.decodeImage(await File(imagePath).readAsBytes());
      return decoded == null ? null : img.bakeOrientation(decoded);
    });
    if (page == null) throw const OcrException();
    final blocks = <RawTextBlock>[];
    for (final box in await _finder.find(page)) {
      final line = img.copyCrop(
        page,
        x: box.left,
        y: box.top,
        width: box.width,
        height: box.height,
      );
      blocks.add(
        RawTextBlock(
          text: await _reader.read(line),
          languages: const [],
          left: box.left.toDouble(),
          top: box.top.toDouble(),
          width: box.width.toDouble(),
          height: box.height.toDouble(),
        ),
      );
    }
    return RawText(blocks);
  }

  @override
  Future<void> close() async {
    await _finder.close();
    await _reader.close();
  }
}
