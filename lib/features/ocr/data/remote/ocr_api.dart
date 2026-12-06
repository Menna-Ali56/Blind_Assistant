import 'package:dio/dio.dart';

import '../../../../core/inference/ocr_result.dart';
import '../../../../core/network/api_config.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/api_paths.dart';
import '../../../../core/network/dio_cancel.dart';
import '../../../../core/tasks/task_cancel_token.dart';
import '../../../../core/utils/json_fields.dart';

class OcrApi {
  const OcrApi(this._dio);

  final Dio _dio;

  Future<OcrResult> read(String imageBase64, {TaskCancelToken? cancel}) async {
    final response = await _dio.post<dynamic>(
      ApiPaths.ocrRead,
      data: {ApiKeys.imageBase64: imageBase64},
      cancelToken: cancel == null ? null : dioCancelOf(cancel),
    );
    return parseSuccess(response.data, OcrResult.fromJson).data;
  }

  /// POST /ocr/read?async=true

  Future<String> submit(String imageBase64, {TaskCancelToken? cancel}) async {
    final response = await _dio.post<dynamic>(
      ApiPaths.ocrRead,
      queryParameters: {ApiQuery.asyncKey: true},
      data: {ApiKeys.imageBase64: imageBase64},
      cancelToken: cancel == null ? null : dioCancelOf(cancel),
    );
    final json = asJsonMap(response.data);
    final task =
        optionalField<Map<String, dynamic>>(json, ApiKeys.data) ?? json;
    return requiredField<String>(task, _taskIdKey);
  }

  static const String _taskIdKey = 'id';
}
