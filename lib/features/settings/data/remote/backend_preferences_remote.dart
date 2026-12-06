import 'package:dio/dio.dart';

import '../../../../core/errors/handlers/error_handler.dart';
import '../../../../core/errors/result/result.dart';
import '../../../../core/network/api_paths.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/preferences_remote.dart';
import 'preferences_wire.dart';

class BackendPreferencesRemote implements PreferencesRemote {
  const BackendPreferencesRemote(
    this._dio, {
    ErrorHandler errorHandler = const ErrorHandler(),
  }) : _errors = errorHandler;

  static const String _logContext = 'preferences_remote';

  final Dio _dio;
  final ErrorHandler _errors;

  @override
  Future<Result<void>> save(AppSettings settings) => _errors.guard(() async {
    await _dio.put<dynamic>(
      ApiPaths.preferences,
      data: PreferencesWire.body(settings),
    );
  }, context: _logContext);
}
