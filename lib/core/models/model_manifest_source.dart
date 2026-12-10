import 'dart:convert';

import 'package:dio/dio.dart';

import '../errors/exceptions/model_exception.dart';
import 'model_manifest.dart';

/// Swap this implementation when the backend endpoint is ready
abstract interface class ModelManifestSource {
  Future<ModelManifest> fetch(String modelId);
}

/// Demo source: a static JSON file shaped as {"models": [ {...} ]}
class StaticManifestSource implements ModelManifestSource {
  const StaticManifestSource(this._dio, this._url);

  final Dio _dio;
  final String _url;

  @override
  Future<ModelManifest> fetch(String modelId) async {
    if (_url.isEmpty) {
      throw const ModelException(message: 'MODEL_MANIFEST_URL is not set');
    }
    // raw.githubusercontent.com serves JSON as text/plain, so Dio would not
    // parse it. Read plain text and decode here
    final response = await _dio.get<String>(
      _url,
      options: Options(responseType: ResponseType.plain),
    );
    final Object? decoded;
    try {
      decoded = jsonDecode(response.data ?? '');
    } on FormatException {
      throw const ModelException(message: 'Manifest is not valid JSON');
    }
    final models = decoded is Map ? decoded['models'] : null;
    if (models is List) {
      for (final item in models.whereType<Map<String, dynamic>>()) {
        if (item['id'] == modelId) return ModelManifest.fromJson(item);
      }
    }
    throw const ModelException(message: 'Model not found in manifest');
  }
}
