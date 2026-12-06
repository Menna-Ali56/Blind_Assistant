import 'package:equatable/equatable.dart';

import '../errors/exceptions/contract_exception.dart';
import '../utils/json_fields.dart';
import 'mobile_action.dart';
import 'voice_intent.dart';

class VoiceCommandResult extends Equatable {
  const VoiceCommandResult({
    required this.userInput,
    required this.detectedIntent,
    required this.spokenResponse,
    this.confidence,
    this.action,
    this.requiresClarification = false,
  });

  factory VoiceCommandResult.fromJson(Map<String, dynamic> json) {
    final intent = VoiceIntent.fromCode(
      optionalField<String>(json, 'detectedIntent'),
    );
    final actionCode = optionalField<String>(json, 'actionToTriggerOnMobile');
    final action = actionCode == null
        ? null
        : MobileAction.fromCode(actionCode);
    if (intent == VoiceIntent.unknown || action == MobileAction.unknown) {
      throw const ContractException();
    }
    return VoiceCommandResult(
      userInput: requiredField<String>(json, 'userInput'),
      detectedIntent: intent,
      confidence: optionalNumber(json, 'confidence'),
      spokenResponse: requiredField<String>(json, 'spokenResponse'),
      action: action,
      requiresClarification:
          optionalField<bool>(json, 'requiresClarification') ?? false,
    );
  }

  final String userInput;
  final VoiceIntent detectedIntent;
  final double? confidence;
  final String spokenResponse;
  final MobileAction? action;
  final bool requiresClarification;

  @override
  List<Object?> get props => [
    userInput,
    detectedIntent,
    confidence,
    spokenResponse,
    action,
    requiresClarification,
  ];
}
