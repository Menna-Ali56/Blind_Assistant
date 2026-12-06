import '../storage/secure_store.dart';
import 'token_pair.dart';

class TokenStore {
  const TokenStore(this._store);

  static const String accessKey = 'auth.access';
  static const String refreshKey = 'auth.refresh';

  final SecureStore _store;

  Future<TokenPair?> load() async {
    final access = await _store.read(accessKey);
    final refresh = await _store.read(refreshKey);
    if (access == null || refresh == null) return null;
    return TokenPair(accessToken: access, refreshToken: refresh);
  }

  Future<void> save(TokenPair pair) async {
    await _store.write(accessKey, pair.accessToken);
    await _store.write(refreshKey, pair.refreshToken);
  }

  Future<void> clear() async {
    await _store.delete(accessKey);
    await _store.delete(refreshKey);
  }
}
