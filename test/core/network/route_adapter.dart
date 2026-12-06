import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

class RouteReply {
  const RouteReply(this.status, this.body);

  final int status;
  final Map<String, dynamic> body;
}

class SeenRequest {
  const SeenRequest(this.path, this.headers, this.data);

  final String path;
  final Map<String, dynamic> headers;
  final Object? data;
}

class RouteAdapter implements HttpClientAdapter {
  RouteAdapter(this.replies);

  final Map<String, List<RouteReply>> replies;
  final List<SeenRequest> seen = [];

  List<SeenRequest> to(String path) =>
      seen.where((request) => request.path == path).toList();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    seen.add(SeenRequest(options.path, Map.of(options.headers), options.data));
    final queue = replies[options.path]!;
    final reply = queue.length > 1 ? queue.removeAt(0) : queue.first;
    return ResponseBody.fromString(
      jsonEncode(reply.body),
      reply.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
