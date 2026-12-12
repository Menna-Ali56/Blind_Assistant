import 'package:equatable/equatable.dart';

/// The disclaimer version the user accepted and when
class DisclaimerRecord extends Equatable {
  const DisclaimerRecord({this.version = 0, this.acceptedAt});

  final int version;
  final DateTime? acceptedAt;

  bool acceptedFor(int current) => acceptedAt != null && version == current;

  @override
  List<Object?> get props => [version, acceptedAt];
}
