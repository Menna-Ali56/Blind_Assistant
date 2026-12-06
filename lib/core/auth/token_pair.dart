import 'package:equatable/equatable.dart';

import '../utils/json_fields.dart';

abstract final class TokenKeys {
  static const String access = 'accessToken';
  static const String refresh = 'refreshToken';
  static const String tokens = 'tokens';
}

class TokenPair extends Equatable {
  const TokenPair({required this.accessToken, required this.refreshToken});

  factory TokenPair.fromJson(Map<String, dynamic> json) => TokenPair(
    accessToken: requiredField<String>(json, TokenKeys.access),
    refreshToken: requiredField<String>(json, TokenKeys.refresh),
  );

  final String accessToken;
  final String refreshToken;

  @override
  List<Object> get props => [accessToken, refreshToken];
}
