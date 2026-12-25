import '../entities/parsed_command.dart';

abstract interface class CommandSink {
  /// Runs the command and speaks its answer
  void onCommand(ParsedCommand command);

  /// Runs the command and gives its answer to the caller to speak
  Future<String?> run(ParsedCommand command);
}
