import 'lite_settings.dart';

/// The number the app uses for row [label] of the model label list
///
/// The model keeps empty rows between names and the app list has none.
/// Gives null for an empty row.
int? appLabelOf(int label) {
  if (LiteSettings.emptyLabels.contains(label)) return null;
  final skipped = LiteSettings.emptyLabels.where((empty) => empty < label);
  return label - skipped.length;
}
