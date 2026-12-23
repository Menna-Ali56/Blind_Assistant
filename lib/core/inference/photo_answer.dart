import 'package:equatable/equatable.dart';

import '../constants/app_defaults.dart';
import '../utils/json_fields.dart';

/// The answer to one question about one photo
class PhotoAnswer extends Equatable {
  const PhotoAnswer({required this.answer, required this.confidence});

  factory PhotoAnswer.fromJson(Map<String, dynamic> json) => PhotoAnswer(
    answer: requiredField<String>(json, 'answer'),
    confidence: readConfidence(json),
  );

  final String answer;
  final double confidence;

  bool get isSure => confidence >= AppDefaults.localConfidenceThreshold;

  @override
  List<Object?> get props => [answer, confidence];
}
