import '../../../core/output/output.dart';
import '../data/detector_settings.dart';
import '../domain/entities/object_mention.dart';
import 'cubit/detection_stage.dart';
import 'texts/detection_texts.dart';
import 'texts/detection_texts_lookup.dart';

/// Speaks what was found and skips the same sentence said a moment ago
class DetectionVoice {
  DetectionVoice({
    required this._output,
    required this._languageCode,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final OutputCoordinator _output;
  final String Function() _languageCode;
  final DateTime Function() _now;
  String? _last;
  DateTime? _lastAt;
  bool _toldDark = false;

  DetectionTexts get texts => detectionTextsFor(_languageCode());

  void stage(DetectionStage stage, {bool warns = false}) {
    if (warns) return _submit(texts.warningsOn);
    if (stage == DetectionStage.idle || stage == DetectionStage.running) return;
    final urgent =
        stage == DetectionStage.failed || stage == DetectionStage.modelMissing;
    _submit(texts.spoken(stage), urgent: urgent);
  }

  /// Waits its turn by staying silent while anything else is spoken, the
  /// next frame brings a newer list anyway
  ///
  /// With [onlyDark] things are not listed because the warnings tell about
  /// them, only a dark place is told and only once until there is light
  void mentions(
    List<ObjectMention> items,
    double? light, {
    bool onlyDark = false,
  }) {
    if (_output.isBusy) return;
    final isDark = light != null && light < DetectorSettings.darkBelow;
    if (onlyDark) {
      if (isDark && !_toldDark) _submit(texts.tooDark);
      _toldDark = isDark;
      return;
    }
    final text = texts.sentence(items, isDark: isDark);
    final now = _now();
    final lastAt = _lastAt;
    final recent =
        lastAt != null && now.difference(lastAt) < DetectorSettings.repeatAfter;
    if (text == _last && recent) return;
    _last = text;
    _lastAt = now;
    _submit(text);
  }

  /// Says it again even if it was said a moment ago
  void repeat(List<ObjectMention> items) {
    cancel();
    _last = texts.sentence(items);
    _lastAt = _now();
    _submit(texts.sentence(items));
  }

  void cancel() => _output.cancelOwner(DetectorSettings.ownerId);

  void _submit(String text, {bool urgent = false}) => _output.submit(
    OutputMessage(
      text: text,
      languageCode: _languageCode(),
      priority: urgent ? OutputPriority.high : OutputPriority.normal,
      key: DetectorSettings.ownerId,
      ownerId: DetectorSettings.ownerId,
    ),
  );
}
