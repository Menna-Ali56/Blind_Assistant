import 'dart:async';

import 'package:go_router/go_router.dart';

import '../../../core/execution/execution.dart';
import '../../../core/output/output_module.dart';
import '../../settings/settings_route.dart';
import '../domain/entities/command_outcome.dart';
import '../domain/entities/voice_command.dart';
import '../domain/repositories/command_provider.dart';
import 'feature_entries.dart';
import 'texts/vision_command_texts_lookup.dart';
import 'vision_command_spec.dart';

/// Opens a camera feature or says clearly why it can not open now
class VisionCommands implements CommandProvider {
  VisionCommands({
    required this._entries,
    required this._router,
    required this._navigator,
    this._languageCode = defaultLanguageCode,
  });

  final FeatureEntries _entries;
  final ExecutionRouter Function() _router;
  final GoRouter Function() _navigator;
  final String Function() _languageCode;

  @override
  late final List<VoiceCommand> commands = List.unmodifiable(
    visionCommandSpecs.map(_commandFor),
  );

  VoiceCommand _commandFor(VisionCommandSpec spec) => VoiceCommand(
    id: spec.id,
    run: (slots) async {
      final texts = visionCommandTextsFor(_languageCode());
      final path = _entries.pathFor(spec.id);
      if (path == null) return CommandOutcome(spoken: texts.notReady);
      final reason = _blockedBy(spec.feature);
      if (reason == null || reason == UnavailableReason.permissionMissing) {
        _open(path);
        return const CommandOutcome();
      }
      final name = texts.nameOf(spec.id);
      if (reason == UnavailableReason.consentMissing) {
        _open(settingsPath);
        return CommandOutcome(spoken: texts.consent(name));
      }
      return CommandOutcome(spoken: texts.offline(name, spec.offlineHint));
    },
  );

  UnavailableReason? _blockedBy(ExecutionFeature? feature) {
    if (feature == null) return null;
    final decision = _router().route(feature);
    return decision is Unavailable ? decision.reason : null;
  }

  void _open(String path) => unawaited(_navigator().push<void>(path));
}
