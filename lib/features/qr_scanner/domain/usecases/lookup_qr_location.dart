import 'dart:convert';

import '../../data/qr_scanner_settings.dart';
import '../entities/qr_location.dart';

/// Turns the text of a scanned QR code into a start point
///
/// Accepted shapes are a plain code, a link with the code in its query or
/// last path segment and a small JSON object. Anything with control
/// characters, empty text or an overlong value is not a start point and
/// gives null so the scanner keeps looking.
class LookupQrLocation {
  const LookupQrLocation();

  static const List<String> codeKeys = [
    'code',
    'qr',
    'qrcode',
    'qr_code',
    'currentqrcode',
    'id',
    'location',
  ];
  static const List<String> labelKeys = ['name', 'label', 'title'];

  static final RegExp _control = RegExp(r'[\u0000-\u001F\u007F]');

  QrLocation? call(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return null;
    final fromJson = _fromJson(text);
    if (fromJson != null) return fromJson;
    // A JSON-looking payload must not fall through and become a plain code.
    if (text.startsWith('{')) return null;
    final fromLink = _fromLink(text);
    if (fromLink != null) return fromLink;
    return _make(text);
  }

  QrLocation? _fromJson(String text) {
    if (!text.startsWith('{')) return null;
    try {
      final decoded = jsonDecode(text);
      if (decoded is! Map<String, dynamic>) return null;
      final fields = {
        for (final entry in decoded.entries)
          entry.key.toLowerCase(): entry.value,
      };
      final code = _firstText(fields, codeKeys);
      return code == null
          ? null
          : _make(code, label: _firstText(fields, labelKeys));
    } on FormatException {
      return null;
    }
  }

  QrLocation? _fromLink(String text) {
    final uri = Uri.tryParse(text);
    if (uri == null || !uri.hasScheme || uri.scheme.length < 2) return null;
    if (uri.host.isEmpty && uri.pathSegments.isEmpty && uri.query.isEmpty) {
      return null;
    }
    final query = {
      for (final entry in uri.queryParameters.entries)
        entry.key.toLowerCase(): entry.value,
    };
    final code = _firstText(query, codeKeys) ?? _lastSegment(uri);
    return code == null
        ? null
        : _make(code, label: _firstText(query, labelKeys));
  }

  String? _lastSegment(Uri uri) {
    final segments = uri.pathSegments.where((s) => s.isNotEmpty);
    if (segments.isNotEmpty) return segments.last;
    // custom schemes such as baseer://ENTRANCE_1 keep the code in the host
    return uri.host.isEmpty ? null : uri.host;
  }

  String? _firstText(Map<String, Object?> fields, List<String> keys) {
    for (final key in keys) {
      final value = fields[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
      if (value is num) return value.toString();
    }
    return null;
  }

  QrLocation? _make(String code, {String? label}) {
    final clean = code.trim();
    if (clean.isEmpty ||
        clean.length > QrScannerSettings.maxCodeLength ||
        _control.hasMatch(clean)) {
      return null;
    }
    return QrLocation(code: clean, label: label);
  }
}
