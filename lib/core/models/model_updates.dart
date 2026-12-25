import 'dart:async';

import '../errors/handlers/error_logger.dart';
import '../network/connectivity_monitor.dart';
import 'model_repository.dart';

/// Brings newer models while the app is open and the network is free
///
/// A new file is used from the next start of the app. The list of downloads
/// decides, so an older version in it takes the phone back to that version.
class ModelUpdates {
  ModelUpdates({
    required this._repository,
    required this._connectivity,
    required this._bundled,
    this._logger = const ErrorLogger(),
  });

  static const String logContext = 'model_updates';

  final ModelRepository _repository;
  final ConnectivityMonitor _connectivity;
  final ErrorLogger _logger;

  /// The hash of the file inside the app for each model name
  final Map<String, String> _bundled;
  final Set<String> _done = {};
  StreamSubscription<bool>? _changes;
  bool _isRunning = false;

  Future<void> start() {
    _changes ??= _connectivity.changes.listen((_) => unawaited(_run()));
    return _run();
  }

  Future<void> stop() async {
    await _changes?.cancel();
    _changes = null;
  }

  Future<void> _run() async {
    if (_isRunning) return;
    _isRunning = true;
    for (final MapEntry(key: id, value: hash) in _bundled.entries) {
      if (_done.contains(id) || !_connectivity.isUnmetered) continue;
      if (await _update(id, hash)) _done.add(id);
    }
    _isRunning = false;
  }

  Future<bool> _update(String id, String bundledHash) async {
    final checked = await _repository.check(id);
    return checked.fold(
      onFailure: _failed,
      onSuccess: (check) async {
        if (check.manifest.sha256 == bundledHash) {
          return (await _repository.useBundled(
            id,
          )).fold(onSuccess: (_) => true, onFailure: _failed);
        }
        if (check.status == ModelStatus.upToDate) return true;
        final installed = await _repository.install(
          check.manifest,
          onProgress: (_) {},
        );
        return installed.fold(onSuccess: (_) => true, onFailure: _failed);
      },
    );
  }

  bool _failed(Object failure) {
    _logger.log(failure, StackTrace.current, context: logContext);
    return false;
  }
}
