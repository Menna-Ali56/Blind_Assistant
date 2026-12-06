import '../errors/failures/api_failure.dart';
import '../errors/failures/failure.dart';
import '../errors/handlers/error_handler.dart';
import '../errors/result/result.dart';
import '../tasks/task_controller.dart';
import 'logout_api.dart';
import 'token_store.dart';

class Logout {
  const Logout(this._api, this._tokens, this._tasks, this._errors);

  static const String _logContext = 'logout';
  static const String _unauthorizedCode = 'ERR_UNAUTHORIZED';

  final LogoutApi _api;
  final TokenStore _tokens;
  final TaskController _tasks;
  final ErrorHandler _errors;

  Future<Result<void>> call() async {
    _tasks.cancelAll();
    final stored = await _tokens.load();
    Result<void> result = const ResultSuccess<void>(null);
    if (stored != null) {
      result = await _errors.guard<void>(_api.logout, context: _logContext);
    }
    await _tokens.clear();
    return result.fold<Result<void>>(
      onSuccess: (_) => result,
      onFailure: (failure) => _isAlreadySignedOut(failure)
          ? const ResultSuccess<void>(null)
          : result,
    );
  }

  bool _isAlreadySignedOut(Failure failure) =>
      failure is ApiFailure && failure.errorCode == _unauthorizedCode;
}
