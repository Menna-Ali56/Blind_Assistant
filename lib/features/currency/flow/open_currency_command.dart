import 'dart:async';

import '../../../core/inference/mobile_action.dart';
import '../../voice_assistant/domain/entities/command_outcome.dart';
import '../../voice_assistant/domain/entities/voice_command.dart';
import '../../voice_assistant/domain/repositories/command_provider.dart';
import 'currency_flow.dart';

class OpenCurrencyCommand implements CommandProvider {
  OpenCurrencyCommand({required this._flow});

  final CurrencyFlow Function() _flow;

  @override
  late final List<VoiceCommand> commands = [
    VoiceCommand(
      id: MobileAction.openCameraCurrency.code,
      run: (slots) async {
        unawaited(_flow().start());
        return const CommandOutcome();
      },
    ),
  ];
}
