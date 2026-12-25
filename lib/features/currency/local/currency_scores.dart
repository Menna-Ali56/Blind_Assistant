import 'dart:math' as math;

import '../../../core/inference/currency_result.dart';
import 'currency_model_settings.dart';

/// Turns the raw model outputs into the best note and how sure the model is
///
/// A model may give one more output after the notes for a photo with no known
/// note. A high score there lowers the confidence of the best note.
CurrencyResult currencyFromLogits(List<double> logits) {
  const notes = CurrencyModelSettings.denominations;
  final known = logits.length == notes.length;
  final withUnknown = logits.length == notes.length + 1;
  if (!known && !withUnknown || logits.any((v) => !v.isFinite)) {
    throw const FormatException('unexpected currency model output');
  }
  final top = logits.take(notes.length).reduce(math.max);
  final total = logits.fold(0.0, (sum, v) => sum + math.exp(v - top));
  return CurrencyResult(
    denomination: notes[logits.indexOf(top)],
    currency: CurrencyModelSettings.currencyCode,
    spokenAnnouncement: '',
    condition: '',
    confidence: 1 / total,
  );
}
