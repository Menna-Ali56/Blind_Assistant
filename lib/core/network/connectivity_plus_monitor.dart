import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import 'connectivity_monitor.dart';

class ConnectivityPlusMonitor implements ConnectivityMonitor {
  ConnectivityPlusMonitor([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  final StreamController<bool> _changes = StreamController<bool>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  static const Set<ConnectivityResult> _free = {
    ConnectivityResult.wifi,
    ConnectivityResult.ethernet,
  };
  bool _online = false;
  bool _unmetered = false;

  @override
  bool get isOnline => _online;

  @override
  bool get isUnmetered => _unmetered;

  @override
  Stream<bool> get changes => _changes.stream;

  @override
  Future<void> start() async {
    _update(await _connectivity.checkConnectivity());
    _subscription ??= _connectivity.onConnectivityChanged.listen(_update);
  }

  @override
  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  void _update(List<ConnectivityResult> results) {
    _unmetered = results.any(_free.contains);
    final online = results.any((item) => item != ConnectivityResult.none);
    final changed = online != _online;
    _online = online;
    if (changed && !_changes.isClosed) _changes.add(online);
  }
}
