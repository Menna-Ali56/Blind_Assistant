import 'dart:io';

import 'package:baseer/core/models/bundled/verified_model_file.dart';
import 'package:baseer/features/object_detection/data/ort/ort_model.dart';
import 'package:baseer/features/ocr/recognition/arabic/ink_line_finder.dart';
import 'package:baseer/features/ocr/recognition/arabic/line_detection_settings.dart';
import 'package:baseer/features/ocr/recognition/arabic/ort_line_finder.dart';
import 'package:baseer/features/ocr/recognition/arabic/text_line_finder.dart';
import 'package:baseer/features/ocr/recognition/ocr_recognition_module.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:image/image.dart' as img;

const _byModel = LineBox(left: 1, top: 1, width: 9, height: 9);
const _byInk = LineBox(left: 2, top: 2, width: 9, height: 9);

class _Ink implements TextLineFinder {
  @override
  Future<List<LineBox>> find(img.Image page) async => const [_byInk];

  @override
  Future<void> close() async {}
}

/// Checks the file for real and answers without running the model
class _Finder extends OrtLineFinder {
  _Finder({required super.modelFile, required super.open, this.breaks = false})
    : super(simple: _Ink());

  final bool breaks;

  @override
  Future<List<LineBox>> detect(OrtModel model, img.Image page) async =>
      breaks ? throw StateError('broken model') : const [_byModel];
}

void main() {
  late Directory root;
  late File model;
  var opened = 0;
  final page = img.Image(width: 20, height: 20);

  setUp(() async {
    opened = 0;
    root = await Directory.systemTemp.createTemp('line_finder');
    model = File('${root.path}/ocr/${LineDetectionSettings.modelFile}');
    await model.create(recursive: true);
    await model.writeAsString('the model');
  });
  tearDown(() => root.delete(recursive: true));

  Future<_Finder> finder({bool breaks = false}) async => _Finder(
    modelFile: VerifiedModelFile(
      folder: () async => root,
      subfolder: 'ocr',
      fileName: LineDetectionSettings.modelFile,
      expectedHash: await sha256OfFile(model.path),
    ),
    open: (_) async {
      opened++;
      return const OrtModel(env: 0, session: 0);
    },
    breaks: breaks,
  );

  test('the right file is opened once and finds the lines', () async {
    final right = await finder();
    expect(await right.find(page), [_byModel]);
    await right.find(page);
    expect(opened, 1);
  });

  test('a changed or missing file leaves the work to the ink', () async {
    final changed = await finder();
    await model.writeAsString('another model');
    expect(await changed.find(page), [_byInk]);
    await model.delete();
    expect(await changed.find(page), [_byInk]);
    expect(opened, 0);
  });

  test('a model that breaks leaves the work to the ink', () async {
    expect(await (await finder(breaks: true)).find(page), [_byInk]);
  });

  test('the hash alone turns the detection model on', () {
    final locator = GetIt.asNewInstance();
    TextLineFinder built(String sha256) =>
        OcrRecognitionModule(linesSha256: sha256).lineFinder(locator);
    expect(built(''), isA<InkLineFinder>());
    expect(built('hash'), isA<OrtLineFinder>());
  });
}
