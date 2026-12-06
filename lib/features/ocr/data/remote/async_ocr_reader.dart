import '../../../../core/errors/exceptions/contract_exception.dart';
import '../../../../core/errors/failures/cancelled_failure.dart';
import '../../../../core/inference/ocr_result.dart';
import '../../../../core/remote_tasks/remote_task_poller.dart';
import '../../../../core/tasks/task_cancel_token.dart';
import '../../../../core/tasks/task_cancelled_exception.dart';
import 'ocr_api.dart';

class AsyncOcrReader {
  AsyncOcrReader({required this._api, required this._poller});

  final OcrApi _api;
  final RemoteTaskPoller _poller;
  TaskCancelToken? _current;

  void cancel() => _current?.cancel();

  Future<OcrResult> read(String imageDataUri) async {
    final token = _current = TaskCancelToken();

    try {
      final taskId = await _api.submit(imageDataUri, cancel: token);
      final task = await _poller.waitFor(taskId, token);
      final raw = task.result;

      if (raw == null) throw const ContractException();

      return OcrResult.fromJson(raw);
    } on TaskCancelledException {
      throw const CancelledFailure();
    } finally {
      if (identical(_current, token)) {
        _current = null;
      }
    }
  }
}
