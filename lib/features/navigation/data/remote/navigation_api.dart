import 'package:dio/dio.dart';

import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/api_paths.dart';
import '../../../../core/network/dio_cancel.dart';
import '../../../../core/tasks/task_cancel_token.dart';
import '../../domain/entities/navigation_destination.dart';
import '../../domain/entities/navigation_route_result.dart';
import 'navigation_constants.dart';

class NavigationApi {
  const NavigationApi(this._dio);

  final Dio _dio;

  Future<List<NavigationDestination>> destinations({
    TaskCancelToken? cancel,
  }) async {
    final response = await _dio.get<dynamic>(
      ApiPaths.navigationDestinations,
      cancelToken: cancel == null ? null : dioCancelOf(cancel),
    );
    return parseSuccessList(response.data, NavigationDestination.fromJson).data;
  }

  Future<NavigationRouteResult> calculateRoute({
    required String currentQrCode,
    required String destinationId,
    TaskCancelToken? cancel,
  }) async {
    final response = await _dio.post<dynamic>(
      ApiPaths.navigationRoute,
      data: {
        NavigationConstants.currentQrCodeKey: currentQrCode,
        NavigationConstants.destinationIdKey: destinationId,
      },
      cancelToken: cancel == null ? null : dioCancelOf(cancel),
    );
    return parseSuccess(response.data, NavigationRouteResult.fromJson).data;
  }
}
