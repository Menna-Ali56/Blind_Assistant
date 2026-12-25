import '../../ocr/domain/quality/quality_thresholds.dart';
import '../domain/entities/detector_limits.dart';
import '../domain/usecases/pick_mentions.dart';

abstract final class DetectorSettings {
  static const String modelsFolder = 'vision_models';
  static const String modelFile = 'dfine_small_int8.onnx';

  /// Give the hash of a new file with DETECTOR_SHA256
  static const String modelSha256 = String.fromEnvironment(
    'DETECTOR_SHA256',
    defaultValue:
        '34b328ec83411818f2bcc745c22e228e51c0d51e5d6c3c9de3f417059a98374e',
  );

  static const String inputName = 'pixel_values';
  static const String logitsName = 'logits';
  static const String boxesName = 'pred_boxes';
  static const int inputSize = 640;
  static const int threads = 4;
  static const int channels = 3;
  static const int classCount = 80;
  static const int boxValues = 4;
  static const double logitLimit = 50;

  static const double minScore = 0.5;
  static const double sureScore = 0.7;
  static const int maxMentions = 3;
  static const PickMentions pick = PickMentions(
    maxMentions: maxMentions,
    sureScore: sureScore,
    leftEdge: leftEdge,
    rightEdge: rightEdge,
  );

  /// The same limit a photo has before it is called too dark
  static final double darkBelow = QualityThresholds.seed.minBrightness;

  static const double leftEdge = 1 / 3;
  static const double rightEdge = 2 / 3;

  static const int maxFailures = 3;

  /// No finished detection for this long counts as a stall. On the test phone
  /// a result took 3.2 seconds and more than 6 while speech was prepared
  static const Duration stallTimeout = Duration(seconds: 10);

  /// The first result comes while the camera starts and warnings are prepared
  static const Duration firstResultTimeout = Duration(seconds: 15);
  static const DetectorLimits limits = DetectorLimits(
    stall: stallTimeout,
    first: firstResultTimeout,
  );
  static const Duration repeatAfter = Duration(seconds: 8);
  static const Duration pause = Duration(milliseconds: 300);

  static const String ownerId = 'live_detection';
  static const String reportSource = 'live_detection';
}
