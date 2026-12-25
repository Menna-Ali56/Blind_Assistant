import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const String modelText = 'a model from the fake server';
const String modelFile = '/currency.onnx';
const String modelSignature = 'signed';

/// Gives the list of models and the only file in it
Future<void> serveModels(HttpRequest request) async {
  final bytes = utf8.encode(modelText);
  if (request.uri.path == modelFile) {
    request.response.add(bytes);
  } else {
    final item = {
      'id': 'currency',
      'version': '9.0.0',
      'url': 'https://models.test$modelFile',
      'sha256': sha256.convert(bytes).toString(),
      'size': bytes.length,
      'signature': base64Encode(utf8.encode(modelSignature)),
    };
    request.response.write(
      jsonEncode({
        'models': [item],
      }),
    );
  }
  await request.response.close();
}

/// Gives the app a real folder for models while [use] runs
Future<void> withModelFolder(
  TestDefaultBinaryMessenger messenger,
  Future<void> Function() use,
) async {
  final folder = await Directory.systemTemp.createTemp('model_download');
  messenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (_) async => folder.path,
  );
  try {
    await use();
  } finally {
    await folder.delete(recursive: true);
  }
}

Future<String> readModel(String path) => File(path).readAsString();
