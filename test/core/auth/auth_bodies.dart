import 'package:baseer/core/auth/token_pair.dart';

const TokenPair oldTokens = TokenPair(
  accessToken: 'old-access',
  refreshToken: 'old-refresh',
);

Map<String, dynamic> guestBody(String access, String refresh) => {
  'success': true,
  'statusCode': 201,
  'data': {
    'user': {'id': 'user-1'},
    'tokens': {'accessToken': access, 'refreshToken': refresh},
  },
};

Map<String, dynamic> tokenBody(String access, String refresh) => {
  'success': true,
  'statusCode': 200,
  'data': {'accessToken': access, 'refreshToken': refresh},
};

Map<String, dynamic> errorBody(int status, String code) => {
  'success': false,
  'statusCode': status,
  'errorCode': code,
  'message': 'x',
};
