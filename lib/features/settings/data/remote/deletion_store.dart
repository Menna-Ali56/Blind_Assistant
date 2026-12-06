import '../../../../core/storage/secure_store.dart';
import '../../../../core/storage/secure_store_json.dart';
import '../../../../core/utils/json_fields.dart';
import 'deletion_constants.dart';

class PendingDeletion {
  const PendingDeletion({
    required this.idempotencyKey,
    this.requestId,
    this.capability,
  });

  factory PendingDeletion.fromJson(Map<String, dynamic> json) =>
      PendingDeletion(
        idempotencyKey: requiredField<String>(
          json,
          DeletionConstants.keyIdempotency,
        ),
        requestId: optionalField<String>(json, DeletionConstants.keyRequestId),
        capability: optionalField<String>(
          json,
          DeletionConstants.keyCapability,
        ),
      );

  final String idempotencyKey;
  final String? requestId;
  final String? capability;

  bool get hasAcceptedReceipt => requestId != null && capability != null;

  PendingDeletion withReceipt({
    required String id,
    required String? newCapability,
  }) => PendingDeletion(
    idempotencyKey: idempotencyKey,
    requestId: id,
    capability: newCapability ?? capability,
  );

  Map<String, dynamic> toJson() => {
    DeletionConstants.keyIdempotency: idempotencyKey,
    DeletionConstants.keyRequestId: requestId,
    DeletionConstants.keyCapability: capability,
  };
}

class DeletionStore {
  const DeletionStore(this._store);

  final SecureStore _store;

  Future<PendingDeletion?> load() async {
    final json = await _store.readJson(DeletionConstants.storageKey);
    return json == null ? null : PendingDeletion.fromJson(json);
  }

  Future<void> save(PendingDeletion pending) =>
      _store.writeJson(DeletionConstants.storageKey, pending.toJson());

  Future<void> clear() => _store.delete(DeletionConstants.storageKey);
}
