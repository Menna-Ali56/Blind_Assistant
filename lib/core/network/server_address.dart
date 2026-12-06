import 'dart:async';

import '../errors/handlers/error_handler.dart';
import '../errors/result/result.dart';
import '../storage/secure_store.dart';
import 'api_config.dart';
import 'server_address_constants.dart';
import 'server_address_validator.dart';

export 'server_address_validator.dart';

/// Validates stores and notifies changes to backend server base URL
class ServerAddress {
  ServerAddress(
    SecureStore store, {
    String defaultUrl = ApiConfig.baseUrl,
    ErrorHandler errorHandler = const ErrorHandler(),
    Future<void> Function()? onAddressChanged,
  }) : this._init(
         store,
         normalize(defaultUrl) ?? ServerAddressConstants.empty,
         errorHandler,
         onAddressChanged,
       );

  ServerAddress._init(
    this._store,
    this._defaultUrl,
    this._errors,
    this._onAddressChanged,
  );

  final SecureStore _store;
  final String _defaultUrl;
  final ErrorHandler _errors;
  final Future<void> Function()? _onAddressChanged;
  final StreamController<String> _changes =
      StreamController<String>.broadcast();
  String _stored = ServerAddressConstants.empty;

  String get current => _stored.isNotEmpty ? _stored : _defaultUrl;

  bool get hasAddress => current.isNotEmpty;

  bool get needsSetup => _stored.isEmpty && _defaultUrl.isEmpty;

  String get apiBaseUrl => current.isEmpty
      ? ServerAddressConstants.empty
      : '$current${ApiConfig.apiPrefix}';

  Stream<String> get changes => _changes.stream;

  static String? normalize(String raw) => ServerAddressValidator.normalize(raw);

  Future<void> load() async {
    final result = await _errors.guard(
      () => _store.read(ServerAddressConstants.storageKey),
      context: ServerAddressConstants.logContext,
    );
    final raw = result.fold(onSuccess: (v) => v, onFailure: (_) => null);
    _stored = raw == null
        ? ServerAddressConstants.empty
        : (normalize(raw) ?? ServerAddressConstants.empty);
  }

  Future<Result<String>> save(String raw) async {
    final normalized = normalize(raw);
    if (normalized == null) {
      return const ResultFailure<String>(ServerAddressFailure());
    }
    return _errors.guard(() async {
      final previous = current;
      await _store.write(ServerAddressConstants.storageKey, normalized);
      _stored = normalized;
      if (normalized != previous) {
        await _onAddressChanged?.call();
        if (!_changes.isClosed) _changes.add(normalized);
      }
      return normalized;
    }, context: ServerAddressConstants.logContext);
  }

  Future<void> clear() async {
    _stored = ServerAddressConstants.empty;
    await _store.delete(ServerAddressConstants.storageKey);
    await _onAddressChanged?.call();
  }

  Future<void> dispose() => _changes.close();
}
