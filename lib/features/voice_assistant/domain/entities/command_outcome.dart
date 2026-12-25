import 'package:equatable/equatable.dart';

class CommandOutcome extends Equatable {
  const CommandOutcome({this.spoken, this.isUnanswered = false});

  final String? spoken;

  /// True when the words were heard and no command fits them
  final bool isUnanswered;

  @override
  List<Object?> get props => [spoken, isUnanswered];
}
