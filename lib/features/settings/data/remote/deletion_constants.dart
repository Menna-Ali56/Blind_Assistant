abstract final class DeletionConstants {
  static const String storageKey = 'deletion.pending.v1';
  static const String logContext = 'account_deletion';
  static const String speechKey = 'account_deletion_status';
  static const String speechOwner = 'account_deletion';
  static const String statusAccepted = 'ACCEPTED';
  static const String statusProcessing = 'PROCESSING';
  static const String statusCompleted = 'COMPLETED';
  static const String statusFailed = 'FAILED';
  static const String keyIdempotency = 'idempotencyKey';
  static const String keyRequestId = 'requestId';
  static const String keyCapability = 'capability';
  static const int maxPollAttempts = 5;
  static const Duration pollInterval = Duration(seconds: 2);
}
