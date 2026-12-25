import 'dart:convert';
import 'dart:io';

import 'fake_answers.dart';
import 'fake_model_list.dart';
import 'request_rules.dart';

/// Answers the app on this computer as the contract says, only for tests
class FakeBackend {
  FakeBackend._(this._server) {
    _server.listen(_serve);
  }

  static const String _prefix = '/api/v1';

  final HttpServer _server;

  /// The method and path of every request in order
  final List<String> asked = [];

  /// Requests that a real backend would refuse
  final List<String> problems = [];

  /// The next signed requests are answered as if the session has ended
  bool isSessionOver = false;
  int _taskReads = 0;

  int get port => _server.port;

  static Future<FakeBackend> start() async =>
      FakeBackend._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));

  Future<void> stop() => _server.close(force: true);

  Future<void> _serve(HttpRequest request) async {
    final raw = await request.fold<List<int>>(
      [],
      (all, part) => all..addAll(part),
    );
    final path = request.uri.path;
    if (!path.startsWith(_prefix)) {
      asked.add('${request.method} $path');
      return serveModels(request);
    }
    final name = '${request.method} ${path.substring(_prefix.length)}';
    asked.add(name);
    final rule = requestRules[name];
    if (rule == null) return _refuse(request, 404, 'ERR_NOT_FOUND', name);
    if (!rule.isOpen && !_hasSession(request)) {
      return _send(request, problem(401, 'ERR_UNAUTHORIZED'));
    }
    final wrong = rule.problemWith(_bodyOf(request, raw));
    if (wrong != null) {
      return _refuse(request, 400, 'ERR_VALIDATION_FAILED', '$name $wrong');
    }
    await _send(request, _answer(name, request));
  }

  bool _hasSession(HttpRequest request) =>
      !isSessionOver &&
      request.headers.value('authorization') == 'Bearer $accessToken';

  Map<String, dynamic> _bodyOf(HttpRequest request, List<int> raw) {
    if (raw.isEmpty) return {};
    final type = request.headers.contentType?.mimeType;
    if (type == 'multipart/form-data') {
      final text = latin1.decode(raw);
      final names = RegExp('form-data; name="([^"]+)"').allMatches(text);
      return {for (final match in names) match[1]!: ''};
    }
    return jsonDecode(utf8.decode(raw)) as Map<String, dynamic>;
  }

  Map<String, Object?> _answer(String name, HttpRequest request) {
    switch (name) {
      case 'POST /auth/guest':
        return envelope({'user': const {}, 'tokens': tokens}, 201);
      case 'POST /auth/refresh':
        isSessionOver = false;
        return envelope(tokens);
      case 'POST /deletion/requests':
        if (request.headers.value('idempotency-key') == null) {
          problems.add('$name without a key');
        }
        return envelope({...deletion('ACCEPTED'), 'capability': capability});
      case 'GET /deletion/requests/$deletionId':
        if (request.headers.value('x-deletion-capability') != capability) {
          problems.add('$name without the capability');
        }
        return envelope(deletion('COMPLETED'));
      case 'POST /ocr/read':
        return request.uri.queryParameters['async'] == 'true'
            ? {...task('PENDING'), 'statusCode': 202}
            : envelope(fixture('ocr'));
      case 'GET /tasks/$taskId':
        return envelope(
          _taskReads++ == 0
              ? task('PROCESSING')
              : task('COMPLETED', result: fixture('ocr')),
        );
    }
    return envelope(switch (name) {
      'POST /vision/describe' => fixture('scene_description'),
      'POST /vision/currency' => fixture('currency_recognition'),
      'POST /vision/ask' => askAnswer,
      'GET /navigation/destinations' => fixture('navigation_destinations'),
      'POST /navigation/route' => fixture('navigation_route'),
      'POST /navigation/walk/places' => places,
      'POST /navigation/walk/route' => walk,
      'POST /voice/transcribe' => fixture('voice_transcribe'),
      'POST /voice/command' => openAnswer,
      _ => const <String, Object?>{},
    });
  }

  Future<void> _refuse(
    HttpRequest request,
    int status,
    String code,
    String why,
  ) {
    problems.add(why);
    return _send(request, problem(status, code));
  }

  Future<void> _send(HttpRequest request, Map<String, Object?> body) {
    request.response
      ..statusCode = body['statusCode']! as int
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(body));
    return request.response.close();
  }
}
