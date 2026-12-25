import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injector.dart';
import '../../core/network/server_address.dart';
import '../../core/network/server_address_constants.dart';
import '../../core/output/output.dart';
import 'presentation/texts/server_address_texts_lookup.dart';
import 'settings_route.dart';

export 'settings_route.dart';

GoRouterRedirect serverAddressRedirect(
  ServerAddress address, {
  Set<String> skipPaths = const {},
  void Function()? onRedirect,
  bool enabled = kDebugMode,
}) {
  return (context, state) {
    if (!enabled) return null;
    final location = state.matchedLocation;
    if (location == settingsPath || skipPaths.contains(location)) {
      return null;
    }
    if (address.hasAddress) return null;
    onRedirect?.call();
    return settingsPath;
  };
}

void speakServerAddressRequired({required String Function() languageCode}) {
  if (!sl.isRegistered<OutputCoordinator>()) return;
  final lang = languageCode();
  final texts = serverAddressTextsFor(lang);
  sl<OutputCoordinator>().submit(
    OutputMessage(
      text: texts.setupRequiredSpeech,
      languageCode: lang,
      key: ServerAddressConstants.setupSpeechKey,
      ownerId: ServerAddressConstants.speechOwner,
      priority: OutputPriority.reply,
    ),
  );
}
