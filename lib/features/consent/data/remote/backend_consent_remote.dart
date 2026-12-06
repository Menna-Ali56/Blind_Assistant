import 'package:dio/dio.dart';

import '../../../../core/errors/handlers/error_handler.dart';
import '../../../../core/errors/result/result.dart';
import '../../../../core/network/api_paths.dart';
import '../../domain/entities/consent_record.dart';
import '../../domain/repositories/consent_remote.dart';
import 'consent_wire.dart';

class BackendConsentRemote implements ConsentRemote {
  const BackendConsentRemote(
    this._dio, {
    ErrorHandler errorHandler = const ErrorHandler(),
  }) : _errors = errorHandler;

  static const String _logContext = 'consent_remote';

  final Dio _dio;
  final ErrorHandler _errors;

  @override
  Future<Result<void>> save(ConsentRecord record) => _errors.guard(() async {
    await _dio.put<dynamic>(ApiPaths.consents, data: ConsentWire.body(record));
  }, context: _logContext);
}
