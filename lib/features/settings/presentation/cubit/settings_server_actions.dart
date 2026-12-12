import 'package:dio/dio.dart';

import '../../../../core/constants/app_languages.dart';
import '../../../../core/network/server_address.dart';
import '../../../../core/network/server_address_constants.dart';
import '../../../../core/network/server_health_client.dart';
import '../../../../core/output/output.dart';
import '../../../../core/storage/in_memory_secure_store.dart';
import '../texts/server_address_texts_lookup.dart';
import 'server_address_feedback.dart';

typedef FeedbackOutcome = ({
  String address,
  ServerFeedbackKind kind,
  bool saved,
});

/// Coordinates saving validating testing and speaking server address updates
class SettingsServerActions {
  const SettingsServerActions(
    this._address,
    this._health,
    this._output,
    this._languageCode,
  );

  factory SettingsServerActions.orDefault({
    ServerAddress? address,
    ServerHealthClient? health,
    OutputCoordinator? output,
    String Function()? languageCode,
  }) => SettingsServerActions(
    address ?? ServerAddress(InMemorySecureStore()),
    health ?? ServerHealthClient(Dio()),
    output,
    languageCode ?? _defaultLang,
  );

  static String _defaultLang() => AppLanguages.english;
  final ServerAddress _address;
  final ServerHealthClient _health;
  final OutputCoordinator? _output;
  final String Function() _languageCode;

  String get current => _address.current;

  Future<String> load() async {
    await _address.load();
    return _address.current;
  }

  Future<void> clear() => _address.clear();

  Future<FeedbackOutcome> save(String raw) async {
    final texts = serverAddressTextsFor(_languageCode());
    final result = await _address.save(raw);
    return result.fold(
      onSuccess: (saved) {
        _speak(texts.savedMessage);
        return (address: saved, kind: ServerFeedbackKind.saved, saved: true);
      },
      onFailure: (_) {
        _speak(texts.invalidMessage);
        return (
          address: _address.current,
          kind: ServerFeedbackKind.invalid,
          saved: false,
        );
      },
    );
  }

  Future<ServerFeedbackKind> test(String raw) async {
    final texts = serverAddressTextsFor(_languageCode());
    final candidate = raw.trim().isEmpty ? _address.current : raw;
    if (ServerAddress.normalize(candidate) == null) {
      _speak(texts.invalidMessage);
      return ServerFeedbackKind.invalid;
    }
    final result = await _health.check(candidate);
    final ok = result.fold(onSuccess: (_) => true, onFailure: (_) => false);
    _speak(ok ? texts.testSuccessMessage : texts.testFailedMessage);
    return ok ? ServerFeedbackKind.testOk : ServerFeedbackKind.testFailed;
  }

  void _speak(String text) => _output?.submit(
    OutputMessage(
      text: text,
      languageCode: _languageCode(),
      key: ServerAddressConstants.feedbackSpeechKey,
      ownerId: ServerAddressConstants.speechOwner,
      priority: OutputPriority.high,
    ),
  );
}
