import 'package:equatable/equatable.dart';

class DisclaimerState extends Equatable {
  const DisclaimerState({this.loaded = false, this.accepted = false});

  final bool loaded;
  final bool accepted;

  @override
  List<Object?> get props => [loaded, accepted];
}
