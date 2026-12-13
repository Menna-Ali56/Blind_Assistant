import '../../../core/errors/handlers/error_handler.dart';
import '../../../core/errors/result/result.dart';
import '../../../core/storage/secure_store.dart';
import '../../../core/storage/secure_store_json.dart';
import '../domain/entities/disclaimer_record.dart';
import '../domain/repositories/disclaimer_repository.dart';
import 'disclaimer_record_mapper.dart';
import 'disclaimer_settings.dart';

class DisclaimerRepositoryImpl implements DisclaimerRepository {
  const DisclaimerRepositoryImpl(
    this._store, {
    ErrorHandler errorHandler = const ErrorHandler(),
  }) : _errors = errorHandler;

  final SecureStore _store;
  final ErrorHandler _errors;

  @override
  Future<Result<DisclaimerRecord>> load() => _errors.guard(() async {
    final json = await _store.readJson(DisclaimerSettings.storageKey);
    return json == null
        ? const DisclaimerRecord()
        : DisclaimerRecordMapper.fromJson(json);
  }, context: DisclaimerSettings.logContext);

  @override
  Future<Result<void>> save(DisclaimerRecord record) => _errors.guard(
    () => _store.writeJson(
      DisclaimerSettings.storageKey,
      DisclaimerRecordMapper.toJson(record),
    ),
    context: DisclaimerSettings.logContext,
  );

  @override
  Future<Result<void>> clear() => _errors.guard(
    () => _store.delete(DisclaimerSettings.storageKey),
    context: DisclaimerSettings.logContext,
  );
}
