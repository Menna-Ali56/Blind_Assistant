import 'package:equatable/equatable.dart';

enum ServerFeedbackKind { saved, invalid, insecure, testOk, testFailed }

class ServerAddressFeedback extends Equatable {
  const ServerAddressFeedback(this.kind);

  final ServerFeedbackKind kind;

  bool get isError =>
      kind == ServerFeedbackKind.invalid ||
      kind == ServerFeedbackKind.insecure ||
      kind == ServerFeedbackKind.testFailed;

  @override
  List<Object?> get props => [kind];
}
