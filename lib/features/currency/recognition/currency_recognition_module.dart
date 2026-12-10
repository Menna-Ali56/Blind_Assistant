import 'package:get_it/get_it.dart';

import '../../../core/di/di_module.dart';
import '../../../core/execution/composite_model_catalog.dart';
import '../../../core/execution/local_model_catalog.dart';
import '../../vision/data/processors/vision_processors.dart';
import '../contracts/currency_recognizer.dart';
import '../data/cloud_currency_recognizer.dart';
import '../data/routed_currency_recognizer.dart';
import 'demo_currency_catalog.dart';
import 'demo_currency_recognizer.dart';

// register this before ExecutionModule because it extends the local catalog.
// TODO: the demo model gives fixed answers, so turn it off by default once
// the real model or the backend is connected. Use
// --dart-define=CURRENCY_DEMO=false to test the cloud lane meanwhile
class CurrencyRecognitionModule implements DiModule {
  const CurrencyRecognitionModule({this.demo = _demoDefault});

  static const bool _demoDefault = bool.fromEnvironment(
    'CURRENCY_DEMO',
    defaultValue: true,
  );

  final bool demo;

  @override
  void register(GetIt locator) {
    if (demo) _addCatalog(locator, const DemoCurrencyCatalog());
    if (!locator.isRegistered<CurrencyRecognizer>()) {
      locator.registerLazySingleton<CurrencyRecognizer>(
        () => RoutedCurrencyRecognizer(
          local: demo ? DemoCurrencyRecognizer() : null,
          cloud: CloudCurrencyRecognizer(locator<CurrencyCloudProcessor>()),
        ),
      );
    }
  }

  void _addCatalog(GetIt locator, LocalModelCatalog extra) {
    final LocalModelCatalog? previous =
        locator.isRegistered<LocalModelCatalog>()
        ? locator<LocalModelCatalog>()
        : null;
    if (previous != null) locator.unregister<LocalModelCatalog>();
    locator.registerLazySingleton<LocalModelCatalog>(
      () => CompositeModelCatalog([?previous, extra]),
    );
  }
}
