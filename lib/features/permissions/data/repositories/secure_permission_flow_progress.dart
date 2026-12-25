import 'dart:async';

import '../../../../core/errors/handlers/error_handler.dart';
import '../../../../core/storage/secure_store.dart';
import '../../domain/repositories/permission_flow_progress.dart';

class SecurePermissionFlowProgress implements PermissionFlowProgress {
  SecurePermissionFlowProgress(
    this._store, {
    ErrorHandler errorHandler = const ErrorHandler(),
  }) : _errors = errorHandler;

  static const String storageKey = 'permissions.flow.v1';
  static const String completedValue = 'done';

  static const String _logContext = 'permission_progress';

  final SecureStore _store;
  final ErrorHandler _errors;
  bool _completed = false;

  @override
  bool get isCompleted => _completed;

  /// Broken phone storage asks the questions again and never stops the start
  @override
  Future<void> load() async {
    final saved = await _errors.guard(
      () => _store.read(storageKey),
      context: _logContext,
    );
    _completed = saved.fold(
      onSuccess: (value) => value == completedValue,
      onFailure: (_) => false,
    );
  }

  @override
  void markCompleted() {
    _completed = true;
    unawaited(_persist());
  }

  Future<void> _persist() async {
    try {
      await _store.write(storageKey, completedValue);
    } catch (_) {}
  }
}
