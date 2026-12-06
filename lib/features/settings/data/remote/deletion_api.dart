import 'package:dio/dio.dart';

import '../../../../core/network/api_config.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/api_paths.dart';
import 'deletion_wire.dart';

class DeletionApi {
  const DeletionApi({required Dio authDio, required Dio publicDio})
    : this._init(authDio, publicDio);

  const DeletionApi._init(this._authDio, this._publicDio);

  final Dio _authDio;
  final Dio _publicDio;

  Future<DeletionRequestReceipt> create(String idempotencyKey) async {
    final response = await _authDio.post<dynamic>(
      ApiPaths.deletionRequests,
      data: const <String, Object?>{},
      options: Options(headers: {ApiHeaders.idempotencyKey: idempotencyKey}),
    );
    return parseSuccess(response.data, DeletionRequestReceipt.fromJson).data;
  }

  Future<DeletionStatusSnapshot> getStatus({
    required String requestId,
    required String capability,
  }) async {
    final response = await _publicDio.get<dynamic>(
      ApiPaths.deletionStatus(requestId),
      options: Options(headers: {ApiHeaders.deletionCapability: capability}),
    );
    return parseSuccess(response.data, DeletionStatusSnapshot.fromJson).data;
  }
}
