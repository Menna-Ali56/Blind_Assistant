import 'dart:async';

import 'package:dio/dio.dart';

import '../tasks/task_cancel_token.dart';

CancelToken dioCancelOf(TaskCancelToken token) {
  final cancel = CancelToken();
  unawaited(token.whenCancelled.then((_) => cancel.cancel()));
  return cancel;
}
