import 'package:equatable/equatable.dart';

import '../utils/json_fields.dart';

class VoiceTranscribeResult extends Equatable {
  const VoiceTranscribeResult({
    required this.transcript,
    required this.language,
    this.confidence,
  });

  factory VoiceTranscribeResult.fromJson(Map<String, dynamic> json) =>
      VoiceTranscribeResult(
        transcript: requiredField<String>(json, 'transcript'),
        language: requiredField<String>(json, 'language'),
        confidence: optionalNumber(json, 'confidence'),
      );

  final String transcript;
  final String language;
  final double? confidence;

  @override
  List<Object?> get props => [transcript, language, confidence];
}
