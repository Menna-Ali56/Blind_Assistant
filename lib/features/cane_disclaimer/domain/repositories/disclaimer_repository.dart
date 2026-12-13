import '../../../../core/errors/result/result.dart';
import '../entities/disclaimer_record.dart';

abstract interface class DisclaimerRepository {
  Future<Result<DisclaimerRecord>> load();

  Future<Result<void>> save(DisclaimerRecord record);

  Future<Result<void>> clear();
}
