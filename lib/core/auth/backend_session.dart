import 'dart:async';

import 'package:dio/dio.dart';

import '../errors/failures/api_failure.dart';
import '../errors/failures/retry_hint.dart';
import 'auth_api.dart';
import 'session_provider.dart';
import 'token_pair.dart';
import 'token_store.dart';

typedef _Issued = ({TokenPair pair, bool isNew});

class BackendSession implements SessionProvider {
  BackendSession({
    required AuthApi api,
    required TokenStore tokens,
    required String Function() locale,
  }) : this._init(api, tokens, locale);

  BackendSession._init(this._api, this._tokens, this._locale);

  final AuthApi _api;
  final TokenStore _tokens;
  final String Function() _locale;
  final StreamController<void> _fresh = StreamController<void>.broadcast();
  Future<bool>? _running;

  @override
  Stream<void> get newSessions => _fresh.stream;

  @override
  Future<String?> accessToken() async {
    final stored = await _tokens.load();
    if (stored != null) return stored.accessToken;
    if (!await renew()) return null;
    return (await _tokens.load())?.accessToken;
  }

  @override
  Future<bool> renew() =>
      _running ??= _renewOnce().whenComplete(() => _running = null);

  Future<bool> _renewOnce() async {
    try {
      final stored = await _tokens.load();
      final issued = stored == null
          ? await _newIdentity()
          : await _refreshOrNew(stored);
      await _tokens.save(issued.pair);
      if (issued.isNew) _fresh.add(null);
      return true;
    } on Object {
      return false;
    }
  }

  Future<_Issued> _refreshOrNew(TokenPair stored) async {
    try {
      return (pair: await _api.refresh(stored.refreshToken), isNew: false);
    } on DioException catch (error) {
      if (!_isRejected(error)) rethrow;
      return _newIdentity();
    }
  }

  Future<_Issued> _newIdentity() async =>
      (pair: await _api.guest(locale: _locale()), isNew: true);

  bool _isRejected(DioException error) {
    final failure = error.error;
    return failure is ApiFailure && failure.retryHint == RetryHint.login;
  }
}
