import 'execution_feature.dart';
import 'local_model_catalog.dart';

/// A feature is ready when any of the catalogs says it is
class CompositeModelCatalog implements LocalModelCatalog {
  const CompositeModelCatalog(this._catalogs);

  final List<LocalModelCatalog> _catalogs;

  @override
  bool isReady(ExecutionFeature feature) =>
      _catalogs.any((catalog) => catalog.isReady(feature));
}
