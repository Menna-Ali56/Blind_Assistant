import 'dart:math' as math;

import '../../../core/inference/currency_result.dart';
import 'currency_model_settings.dart';

/// Turns the raw model outputs into the best note and how sure the model is
CurrencyResult currencyFromLogits(List<double> logits) {
  const notes = CurrencyModelSettings.denominations;
  if (logits.length != notes.length || logits.any((v) => !v.isFinite)) {
    throw const FormatException('unexpected currency model output');
  }
  final top = logits.reduce(math.max);
  final total = logits.fold(0.0, (sum, v) => sum + math.exp(v - top));
  return CurrencyResult(
    denomination: notes[logits.indexOf(top)],
    currency: CurrencyModelSettings.currencyCode,
    spokenAnnouncement: '',
    condition: '',
    confidence: 1 / total,
  );
}
