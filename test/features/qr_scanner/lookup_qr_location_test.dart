import 'package:baseer/features/qr_scanner/domain/usecases/lookup_qr_location.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const lookup = LookupQrLocation();

  test('accepts a plain location code and trims whitespace', () {
    final result = lookup('  ENTRANCE_1  ');

    expect(result?.code, 'ENTRANCE_1');
    expect(result?.label, isNull);
  });

  test('reads code and label from a JSON object', () {
    final result = lookup('{"code":"ROOM_12","name":"Meeting room"}');

    expect(result?.code, 'ROOM_12');
    expect(result?.label, 'Meeting room');
  });

  test('reads a code from a URL query parameter', () {
    final result = lookup(
      'https://example.com/scan?code=LIBRARY&label=Library',
    );

    expect(result?.code, 'LIBRARY');
    expect(result?.label, 'Library');
  });

  test('reads the final path segment when the URL has no code query', () {
    final result = lookup('https://example.com/locations/ENTRANCE_2');

    expect(result?.code, 'ENTRANCE_2');
  });

  test('supports custom scheme host codes', () {
    final result = lookup('baseer://ENTRANCE_3');

    expect(result?.code, 'entrance_3');
  });

  test('rejects empty, overlong, and control-character values', () {
    expect(lookup('  '), isNull);
    expect(lookup('x' * 129), isNull);
    expect(lookup('ROOM\n12'), isNull);
  });

  test('rejects malformed JSON without treating it as a location', () {
    expect(lookup('{"code":'), isNull);
  });

  test('uses supported numeric JSON identifiers', () {
    final result = lookup('{"id":42}');

    expect(result?.code, '42');
  });
}
