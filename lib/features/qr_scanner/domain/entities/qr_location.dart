import 'package:equatable/equatable.dart';

/// A start point read from a QR code
///
/// [code] is what the route service receives as the current QR code and
/// [label] is a place name only when the code itself carried one.
class QrLocation extends Equatable {
  const QrLocation({required this.code, this.label});

  final String code;
  final String? label;

  @override
  List<Object?> get props => [code, label];
}
