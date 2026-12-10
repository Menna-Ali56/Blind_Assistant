import 'package:equatable/equatable.dart';

enum ObjectSide { left, ahead, right }

/// What the app says about one object
class ObjectMention extends Equatable {
  const ObjectMention({
    required this.labelId,
    required this.side,
    required this.sure,
  });

  final int labelId;
  final ObjectSide side;
  final bool sure;

  @override
  List<Object?> get props => [labelId, side, sure];
}
