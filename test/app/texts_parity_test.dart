import 'dart:io';

import 'package:baseer/features/object_detection/presentation/texts/object_labels_ar.dart';
import 'package:baseer/features/object_detection/presentation/texts/object_labels_en.dart';
import 'package:flutter_test/flutter_test.dart';

final RegExp _literal = RegExp(
  r"""('(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*")(:?)""",
);
final RegExp _key = RegExp(r"([\w.]+|'[^'\s]+')\s*:");
final RegExp _arabic = RegExp('[\u0600-\u06FF]');

/// The language row shows each language in its own letters
const String _ownName = "'language_arabic': 'العربية',";

String _withoutValues(String source) => source.replaceAllMapped(
  _literal,
  (match) => match[2]!.isEmpty ? ' ' : match[0]!,
);

/// Every field name and map key of a texts file, in order of name
List<String> textKeysOf(String source) =>
    [for (final match in _key.allMatches(_withoutValues(source))) match[1]!]
      ..sort();

void main() {
  final arabicFiles = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('_ar.dart'))
      .toList();

  test('there are texts files to compare', () {
    expect(arabicFiles.length, greaterThan(30));
  });

  test('a missing key is noticed', () {
    const whole = "X(a: 'one', b: 'two: x', c: {K.d: 'y', 'e': 'z'});";
    expect(textKeysOf(whole), ["'e'", 'K.d', 'a', 'b', 'c']);
    expect(
      textKeysOf(whole),
      isNot(textKeysOf(whole.replaceAll("K.d: 'y', ", ''))),
    );
  });

  for (final arabic in arabicFiles) {
    final english = File(arabic.path.replaceAll('_ar.dart', '_en.dart'));
    test('${arabic.path} has the same keys in English', () {
      expect(english.existsSync(), isTrue, reason: 'no English file');
      final source = english.readAsStringSync();
      expect(textKeysOf(source), textKeysOf(arabic.readAsStringSync()));
      expect(source.replaceAll(_ownName, ''), isNot(contains(_arabic)));
    });
  }

  test('no English file is without an Arabic one', () {
    final alone = Directory('lib')
        .listSync(recursive: true)
        .where((file) => file.path.endsWith('_en.dart'))
        .where(
          (file) =>
              !File(file.path.replaceAll('_en.dart', '_ar.dart')).existsSync(),
        );
    expect(alone, isEmpty);
  });

  test('every object has a name in both languages', () {
    expect(arabicObjectLabels.length, englishObjectLabels.length);
  });
}
