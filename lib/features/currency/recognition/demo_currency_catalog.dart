import '../../../core/execution/execution_feature.dart';
import '../../../core/execution/local_model_catalog.dart';

class DemoCurrencyCatalog implements LocalModelCatalog {
  const DemoCurrencyCatalog();

  @override
  bool isReady(ExecutionFeature feature) =>
      feature == ExecutionFeature.currency;
}
