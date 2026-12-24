import 'dart:async';

import 'package:go_router/go_router.dart';

import '../../../core/execution/feature_switches.dart';
import '../../../core/output/output_module.dart';
import '../../navigation/contracts/navigation_controller.dart';
import '../../navigation/navigation_route.dart';
import '../domain/entities/command_outcome.dart';
import '../domain/entities/voice_command.dart';
import '../domain/repositories/command_provider.dart';
import 'guidance_command_ids.dart';
import 'guidance_command_rules.dart';
import 'texts/guidance_command_texts.dart';
import 'texts/guidance_command_texts_lookup.dart';

/// Voice control of indoor navigation. Opening it is allowed from anywhere,
/// every other command needs the navigation screen to be open and in a state
/// where it makes sense, otherwise the person hears why.
class GuidanceCommands implements CommandProvider {
  GuidanceCommands({
    required this._navigation,
    required this._router,
    this._languageCode = defaultLanguageCode,
    this._hasWalking = FeatureSwitches.walkingRoutes,
  });

  final NavigationController Function() _navigation;
  final GoRouter Function() _router;
  final String Function() _languageCode;
  final bool _hasWalking;

  @override
  late final List<VoiceCommand> commands = List.unmodifiable(
    guidanceCommandRules.map(_commandFor),
  );

  VoiceCommand _commandFor(GuidanceCommandRule rule) => VoiceCommand(
    id: rule.id,
    run: (slots) async {
      final texts = guidanceCommandTextsFor(_languageCode());
      if (rule.id == GuidanceCommandIds.walk && !_hasWalking) {
        return CommandOutcome(spoken: texts.walkNotReady);
      }
      final navigation = _navigation();
      final status = navigation.status;
      if (status == NavigationStatus.unavailable) {
        final screen = rule.opens;
        if (screen == null) return CommandOutcome(spoken: texts.notOpen);
        unawaited(_router().push<void>(screen));
        // the walking screen speaks first and says when it is not available
        return screen == navigationPath
            ? CommandOutcome(spoken: texts.opening)
            : const CommandOutcome();
      }
      if (!rule.allowed.contains(status)) {
        return CommandOutcome(spoken: texts.notAvailable);
      }
      final done = rule.act(navigation, slots);
      return done ? const CommandOutcome() : _unmet(texts);
    },
  );

  CommandOutcome _unmet(GuidanceCommandTexts texts) =>
      CommandOutcome(spoken: texts.noSuchDestination);
}
