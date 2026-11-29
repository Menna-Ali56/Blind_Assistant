import '../../../core/execution/execution_feature.dart';
import '../../../core/execution/local_model_catalog.dart';

/// ML Kit ships with the app, so reading documents works offline
class MlKitModelCatalog implements LocalModelCatalog {
  const MlKitModelCatalog();

  static const Set<ExecutionFeature> _ready = {
    ExecutionFeature.documentReading,
  };

  @override
  bool isReady(ExecutionFeature feature) => _ready.contains(feature);
}
