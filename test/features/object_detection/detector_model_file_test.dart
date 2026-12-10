import 'dart:io';

import 'package:baseer/features/object_detection/data/detector_model_file.dart';
import 'package:baseer/features/object_detection/data/detector_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory root;
  var hashed = 0;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('detector_model');
    hashed = 0;
  });
  tearDown(() => root.delete(recursive: true));

  DetectorModelFile modelFile(String hash) => DetectorModelFile(
    folder: () async => root,
    hasher: (path) async {
      hashed++;
      return hash;
    },
    expectedHash: 'good',
  );

  Future<void> placeModel() async {
    final sep = Platform.pathSeparator;
    final folder = Directory(
      '${root.path}$sep${DetectorSettings.modelsFolder}',
    );
    await folder.create();
    await File(
      '${folder.path}$sep${DetectorSettings.modelFile}',
    ).writeAsBytes([1]);
  }

  test('missing file gives null without hashing', () async {
    expect(await modelFile('good').readyPath(), isNull);
    expect(hashed, 0);
  });

  test('wrong hash gives null', () async {
    await placeModel();
    expect(await modelFile('bad').readyPath(), isNull);
  });

  test('good file gives its path and hashes only once', () async {
    await placeModel();
    final file = modelFile('good');

    final first = await file.readyPath();
    final second = await file.readyPath();

    expect(first, endsWith(DetectorSettings.modelFile));
    expect(second, first);
    expect(hashed, 1);
  });

  test('real hasher reads the file', () async {
    await placeModel();
    final sep = Platform.pathSeparator;
    final path =
        '${root.path}$sep${DetectorSettings.modelsFolder}$sep'
        '${DetectorSettings.modelFile}';
    expect(await sha256OfFile(path), hasLength(64));
  });
}
