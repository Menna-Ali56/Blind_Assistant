/// The note classifier made by the AI team and how its input is prepared
abstract final class CurrencyModelSettings {
  static const String modelsFolder = 'currency_models';
  static const String modelFile = 'mobilenetv3_large_egp_fp16.onnx';
  static const String modelSha256 =
      'eaf141b9199a665d42f2f58d517077610a7b8610fc593a7501ff10ddf46e6fca';

  static const String inputName = 'pixel_values';
  static const String outputName = 'logits';
  static const int inputSize = 224;
  static const int channels = 3;
  static const int threads = 2;
  static const List<double> mean = [0.485, 0.456, 0.406];
  static const List<double> std = [0.229, 0.224, 0.225];

  /// Same order as the model outputs
  static const List<int> denominations = [5, 10, 20, 50, 100, 200];
  static const String currencyCode = 'EGP';

  static const String logContext = 'currency_model';
}
