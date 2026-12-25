import 'package:equatable/equatable.dart';

import '../utils/json_fields.dart';

class CurrencyResult extends Equatable {
  const CurrencyResult({
    required this.denomination,
    required this.currency,
    required this.spokenAnnouncement,
    required this.condition,
    required this.confidence,
  });

  factory CurrencyResult.fromJson(Map<String, dynamic> json) {
    final announcement = requiredField<String>(json, 'spokenAnnouncement');
    if (json['status'] == uncertainStatus) {
      return CurrencyResult.uncertain(spokenAnnouncement: announcement);
    }
    return CurrencyResult(
      denomination: requiredField<num>(json, 'denomination').toInt(),
      currency: requiredField<String>(json, 'currency'),
      spokenAnnouncement: announcement,
      condition: optionalField<String>(json, 'condition') ?? '',
      confidence: readConfidence(json),
    );
  }

  /// The server saw the photo but could not tell the note
  const CurrencyResult.uncertain({this.spokenAnnouncement = ''})
    : denomination = 0,
      currency = '',
      condition = '',
      confidence = 0;

  static const String uncertainStatus = 'uncertain';

  final int denomination;
  final String currency;
  final String spokenAnnouncement;
  final String condition;
  final double confidence;

  @override
  List<Object?> get props => [
    denomination,
    currency,
    spokenAnnouncement,
    condition,
    confidence,
  ];
}
