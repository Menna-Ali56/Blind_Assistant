import 'dart:io';

import 'package:baseer/core/models/bundled/verified_model_file.dart';
import 'package:baseer/features/object_detection/data/ort/ort_model.dart';
import 'package:baseer/features/ocr/recognition/arabic/arabic_ocr_settings.dart';
import 'package:baseer/features/ocr/recognition/arabic/arabic_text_engine.dart';
import 'package:baseer/features/ocr/recognition/arabic/line_reader.dart';
import 'package:baseer/features/ocr/recognition/arabic/text_line_finder.dart';
import 'package:baseer/features/ocr/recognition/ocr_recognition_module.dart';
import 'package:baseer/features/ocr/recognition/phone_text_engine.dart';
import 'package:baseer/features/ocr/recognition/text_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:image/image.dart' as img;

class _Latin implements TextEngine {
  int reads = 0;

  @override
  Future<RawText> read(String imagePath) async {
    reads++;
    return const RawText([], latinOnly: true);
  }

  @override
  Future<void> close() async {}
}

class _TwoLines implements TextLineFinder {
  @override
  Future<List<LineBox>> find(img.Image page) async => const [
    LineBox(left: 0, top: 0, width: 40, height: 10),
    LineBox(left: 0, top: 20, width: 30, height: 10),
  ];
}

/// Checks the file for real and answers with the size of each line
class _Reader extends OrtLineReader {
  _Reader({required super.modelFile, required super.open});

  @override
  Future<String> read(img.Image line) async => '${line.width}x${line.height}';

  @override
  Future<void> close() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late File model;
  late String photo;
  late int opened;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('arabic_ocr');
    model = File(
      '${root.path}/${ArabicOcrSettings.modelsFolder}/'
      '${ArabicOcrSettings.modelFile}',
    );
    photo = '${root.path}/page.png';
    await File(
      photo,
    ).writeAsBytes(img.encodePng(img.Image(width: 50, height: 40)));
    opened = 0;
  });
  tearDown(() => root.delete(recursive: true));

  Future<(RawText, int)> read(String hash) async {
    final latin = _Latin();
    final engine = PhoneTextEngine(
      latin: latin,
      arabic: ArabicTextEngine(
        finder: _TwoLines(),
        reader: _Reader(
          modelFile: VerifiedModelFile(
            folder: () async => root,
            subfolder: ArabicOcrSettings.modelsFolder,
            fileName: ArabicOcrSettings.modelFile,
            expectedHash: hash,
          ),
          open: (_) async {
            opened++;
            return const OrtModel(env: 0, session: 0);
          },
        ),
      ),
    );
    return (await engine.read(photo), latin.reads);
  }

  test('the right file is opened once and reads each line', () async {
    await model.create(recursive: true);
    await model.writeAsString('the model');
    final (text, latinReads) = await read(await sha256OfFile(model.path));
    expect(text.blocks.map((block) => block.text), ['40x10', '30x10']);
    expect(text.latinOnly, isFalse);
    expect((opened, latinReads), (1, 0));
  });

  test('a changed file is never opened and the Latin reader works', () async {
    await model.create(recursive: true);
    await model.writeAsString('the model');
    final hash = await sha256OfFile(model.path);
    await model.writeAsString('another model');
    final (text, latinReads) = await read(hash);
    expect(text.latinOnly, isTrue);
    expect((opened, latinReads), (0, 1));
  });

  test('a missing file leaves the Latin reader', () async {
    final (_, latinReads) = await read('any');
    expect((opened, latinReads), (0, 1));
  });

  test('the app needs both the hash and a line finder', () {
    for (final (hash, hasFinder, ready) in const [
      (null, true, false),
      ('hash', false, false),
      ('hash', true, true),
    ]) {
      final locator = GetIt.asNewInstance();
      if (hasFinder) {
        locator.registerSingleton<TextLineFinder>(_TwoLines());
      }
      OcrRecognitionModule(arabicSha256: hash).register(locator);
      final engine = locator<TextEngine>() as PhoneTextEngine;
      expect(engine.hasArabic, ready, reason: '$hash $hasFinder');
    }
  });
}
