import 'dart:async';

import '../../../../core/network/connectivity_monitor.dart';
import '../../../../core/output/output.dart';
import '../../domain/usecases/delete_user_data.dart';
import 'backend_deletion_remote.dart';
import 'deletion_constants.dart';
import 'deletion_store.dart';
import 'deletion_texts_lookup.dart';

class DeletionCoordinator {
  DeletionCoordinator({
    required BackendDeletionRemote remote,
    required DeletionStore store,
    required DeleteUserData deleteUserData,
    required ConnectivityMonitor connectivity,
    required OutputCoordinator output,
    required String Function() languageCode,
  }) : this._init(
         remote,
         store,
         deleteUserData,
         connectivity,
         output,
         languageCode,
       );

  DeletionCoordinator._init(
    this._remote,
    this._store,
    this._deleteUserData,
    this._connectivity,
    this._output,
    this._languageCode,
  );

  final BackendDeletionRemote _remote;
  final DeletionStore _store;
  final DeleteUserData _deleteUserData;
  final ConnectivityMonitor _connectivity;
  final OutputCoordinator _output;
  final String Function() _languageCode;
  StreamSubscription<bool>? _subscription;
  bool _retrying = false;

  void start() {
    _subscription ??= _connectivity.changes.listen((online) {
      if (online) unawaited(retryPending());
    });
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  Future<void> finalizeAfterDelete() async {
    final result = await _remote.pollFinalStatus();
    final texts = deletionTextsFor(_languageCode());
    final completed = result.fold(
      onSuccess: (s) => s.isCompleted,
      onFailure: (_) => false,
    );
    _speak(completed ? texts.completed : texts.failed);
  }

  Future<void> notifyIfOfflinePending() async {
    if (await _store.load() == null) return;
    _speak(deletionTextsFor(_languageCode()).pendingOffline);
  }

  Future<void> retryPending() async {
    if (_retrying || !_connectivity.isOnline) return;
    if (await _store.load() == null) return;
    _retrying = true;
    try {
      final result = await _deleteUserData();
      if (result.isSuccess) await finalizeAfterDelete();
    } finally {
      _retrying = false;
    }
  }

  void _speak(String text) => _output.submit(
    OutputMessage(
      text: text,
      languageCode: _languageCode(),
      key: DeletionConstants.speechKey,
      ownerId: DeletionConstants.speechOwner,
      priority: OutputPriority.reply,
    ),
  );
}
