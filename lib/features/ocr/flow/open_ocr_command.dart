import 'dart:async';

import '../../../core/inference/mobile_action.dart';
import '../../voice_assistant/domain/entities/command_outcome.dart';
import '../../voice_assistant/domain/entities/voice_command.dart';
import '../../voice_assistant/domain/repositories/command_provider.dart';
import 'ocr_flow.dart';

class OpenOcrCommand implements CommandProvider {
  OpenOcrCommand({required this._flow});

  final OcrFlow Function() _flow;

  @override
  late final List<VoiceCommand> commands = [
    VoiceCommand(
      id: MobileAction.openCameraOcr.code,
      run: (slots) async {
        unawaited(_flow().start());
        return const CommandOutcome();
      },
    ),
  ];
}
