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
    bool allowHttp = ServerAddressConstants.allowHttp,
    ErrorHandler errorHandler = const ErrorHandler(),
    Future<void> Function()? onAddressChanged,
  }) : this._init(
         store,
         normalize(defaultUrl) ?? ServerAddressConstants.empty,
         allowHttp,
         errorHandler,
         onAddressChanged,
       );

  ServerAddress._init(
    this._store,
    this._defaultUrl,
    this._allowHttp,
    this._errors,
    this._onAddressChanged,
  );

  final SecureStore _store;
  final String _defaultUrl;
  final bool _allowHttp;
  final ErrorHandler _errors;
  final Future<void> Function()? _onAddressChanged;
  final StreamController<String> _changes =
      StreamController<String>.broadcast();
  String _stored = ServerAddressConstants.empty;

  String get _chosen => _stored.isNotEmpty ? _stored : _defaultUrl;

  /// Empty when the saved address may not be used in this build
  String get current =>
      hasRefusedAddress ? ServerAddressConstants.empty : _chosen;

  bool get hasRefusedAddress => _refuses(_chosen);

  bool get hasAddress => current.isNotEmpty;

  bool get needsSetup => !hasAddress;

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

  /// Gives the clean address or says why it cannot be used
  Result<String> check(String raw) {
    final normalized = normalize(raw);
    if (normalized == null) {
      return const ResultFailure<String>(ServerAddressFailure());
    }
    return _refuses(normalized)
        ? const ResultFailure<String>(InsecureServerAddressFailure())
        : ResultSuccess<String>(normalized);
  }

  bool _refuses(String address) =>
      !_allowHttp && ServerAddressValidator.isPlainHttp(address);

  Future<Result<String>> save(String raw) async {
    final checked = check(raw);
    if (checked is! ResultSuccess<String>) return checked;
    final normalized = checked.data;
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
