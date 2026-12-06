abstract interface class SessionProvider {
  Future<String?> accessToken();

  Future<bool> renew();

  Stream<void> get newSessions;
}

class NoSession implements SessionProvider {
  const NoSession();

  @override
  Future<String?> accessToken() async => null;

  @override
  Future<bool> renew() async => false;

  @override
  Stream<void> get newSessions => const Stream<void>.empty();
}
