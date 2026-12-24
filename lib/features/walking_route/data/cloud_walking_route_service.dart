import 'package:dio/dio.dart';

import '../../../core/errors/failures/model_failure.dart';
import '../../../core/errors/handlers/error_handler.dart';
import '../../../core/errors/result/result.dart';
import '../../../core/execution/execution.dart';
import '../../../core/network/api_config.dart';
import '../../../core/network/api_envelope.dart';
import '../../../core/network/api_paths.dart';
import '../../../core/network/dio_cancel.dart';
import '../../../core/tasks/task_cancel_token.dart';
import '../contracts/walking_route_service.dart';
import '../domain/walk_place.dart';
import '../domain/walk_point.dart';
import '../domain/walk_route.dart';

/// Follows docs/waiting_services.md because the server has no such paths yet
class CloudWalkingRouteService implements WalkingRouteService {
  const CloudWalkingRouteService({
    required this._dio,
    required this._router,
    required this._errors,
    required this._languageCode,
    this._now = DateTime.now,
  });

  /// The errors of this feature are logged without any place or position
  static const String _logContext = 'walking_route';
  static const String _query = 'query';
  static const String _from = 'from';
  static const String _to = 'to';

  final Dio _dio;
  final ExecutionRouter _router;
  final ErrorHandler _errors;
  final String Function() _languageCode;
  final DateTime Function() _now;

  @override
  bool get isReady => true;

  @override
  Future<Result<List<WalkPlace>>> search(
    String text, {
    TaskCancelToken? cancel,
  }) => _guard(() async {
    final response = await _dio.post<dynamic>(
      ApiPaths.walkPlaces,
      data: {_query: text},
      cancelToken: cancel == null ? null : dioCancelOf(cancel),
    );
    return parseSuccessList(response.data, WalkPlace.fromJson).data;
  });

  @override
  Future<Result<WalkRoute>> plan(
    WalkPoint from,
    WalkPlace to, {
    TaskCancelToken? cancel,
  }) => _guard(() async {
    final response = await _dio.post<dynamic>(
      ApiPaths.walkRoute,
      data: {
        _from: from.toJson(),
        _to: to.point.toJson(),
        ApiKeys.language: _languageCode(),
      },
      cancelToken: cancel == null ? null : dioCancelOf(cancel),
    );
    return parseSuccess(
      response.data,
      (json) => WalkRoute.fromJson(json, place: to, plannedAt: _now()),
    ).data;
  });

  Future<Result<T>> _guard<T>(Future<T> Function() call) async =>
      switch (_router.route(ExecutionFeature.walkingRoute)) {
        final Unavailable decision => ResultFailure<T>(decision.toFailure()),
        RunLocal() => ResultFailure<T>(const ModelFailure()),
        RunCloud() => await _errors.guard(call, context: _logContext),
      };
}
