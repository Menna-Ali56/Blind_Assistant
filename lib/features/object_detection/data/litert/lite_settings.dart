import '../../domain/entities/detector_limits.dart';
import '../detector_settings.dart';

/// The model that looks for obstacles
enum ObstacleModel { efficientDet, dfine }

/// EfficientDet Lite0 on the processor of the phone
abstract final class LiteSettings {
  /// Build with OBSTACLE_DFINE to go back to the bigger model
  static const ObstacleModel obstacleModel =
      bool.fromEnvironment('OBSTACLE_DFINE')
      ? ObstacleModel.dfine
      : ObstacleModel.efficientDet;

  static const String modelFile = 'efficientdet_lite0_int8.tflite';

  /// Give the hash of a new file with OBSTACLE_SHA256
  static const String modelSha256 = String.fromEnvironment(
    'OBSTACLE_SHA256',
    defaultValue:
        '0720bf247bd76e6594ea28fa9c6f7c5242be774818997dbbeffc4da460c723bb',
  );

  static const int inputSize = 320;
  static const int threads = 4;
  static const double minScore = DetectorSettings.minScore;

  /// Two boxes of one kind that share this much are the same object
  static const double sameBoxOverlap = 0.5;

  static const List<int> strides = [8, 16, 32, 64, 128];
  static const double anchorScale = 4;
  static const int scalesPerOctave = 3;
  static const List<double> ratios = [1, 2, 0.5];

  /// On the test phone 922 results took 0.6 seconds each and 1.5 at most,
  /// the slowest ever was 2.2. One camera timeout of 3 seconds with a slow
  /// result after it still fits.
  static const Duration stallTimeout = Duration(milliseconds: 5500);
  static const Duration firstResultTimeout = Duration(seconds: 8);
  static const DetectorLimits limits = DetectorLimits(
    stall: stallTimeout,
    first: firstResultTimeout,
  );

  /// Rows of the model label list that have no name
  static const Set<int> emptyLabels = {11, 25, 28, 29, 44, 65, 67, 68, 70, 82};
}
