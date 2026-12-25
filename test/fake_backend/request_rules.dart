/// What a request must have and what else it may have
class RequestRule {
  const RequestRule({
    this.needs = const {},
    this.allows = const {},
    this.isOpen = false,
    this.isAgreed = true,
  });

  final Set<String> needs;
  final Set<String> allows;

  /// True for a path that works without a session
  final bool isOpen;

  /// False for a path that the backend does not have yet
  final bool isAgreed;

  String? problemWith(Map<String, dynamic> body) {
    final missing = needs.difference(body.keys.toSet());
    if (missing.isNotEmpty) return 'missing $missing';
    final extra = body.keys.toSet().difference({...needs, ...allows});
    return extra.isEmpty ? null : 'unknown $extra';
  }
}

const RequestRule _image = RequestRule(needs: {'imageBase64'});

/// Copied from the API description of the backend
const Map<String, RequestRule> requestRules = {
  'GET /health': RequestRule(isOpen: true),
  'POST /auth/guest': RequestRule(
    allows: {'preferredLanguage', 'devicePlatform'},
    isOpen: true,
  ),
  'POST /auth/refresh': RequestRule(
    needs: {'refreshToken'},
    allows: {'devicePlatform'},
    isOpen: true,
  ),
  'POST /auth/logout': RequestRule(allows: {'refreshToken'}),
  'PUT /users/me/consents': RequestRule(needs: {'consents'}),
  'PUT /users/me/preferences': RequestRule(
    allows: {
      'speechRate',
      'highContrastEnabled',
      'hapticEnabled',
      'hapticIntensity',
      'voiceWakeWordEnabled',
    },
  ),
  'POST /deletion/requests': RequestRule(),
  'GET /deletion/requests/deletion-1': RequestRule(isOpen: true),
  'POST /ocr/read': _image,
  'GET /tasks/task-1': RequestRule(),
  'POST /tasks/task-1/cancel': RequestRule(),
  'POST /vision/describe': _image,
  'POST /vision/currency': _image,
  'GET /navigation/destinations': RequestRule(isOpen: true),
  'POST /navigation/route': RequestRule(
    needs: {'currentQrCode', 'destinationId'},
    isOpen: true,
  ),
  'POST /voice/transcribe': RequestRule(needs: {'audio'}, allows: {'language'}),
  'POST /voice/command': RequestRule(
    needs: {'userSpeech'},
    allows: {'language'},
  ),
  'POST /vision/ask': RequestRule(
    needs: {'imageBase64', 'question', 'language'},
    isAgreed: false,
  ),
  'POST /navigation/walk/places': RequestRule(
    needs: {'query'},
    isAgreed: false,
  ),
  'POST /navigation/walk/route': RequestRule(
    needs: {'from', 'to', 'language'},
    isAgreed: false,
  ),
};
