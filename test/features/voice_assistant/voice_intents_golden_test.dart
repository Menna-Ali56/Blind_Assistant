import 'dart:convert';
import 'dart:io';

import 'package:baseer/features/voice_assistant/data/local_voice_settings.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voice_intents/voice_intents.dart';

const String _goldenPath = 'test/fixtures/voice_intents/golden.json';
const String _run3Hash =
    '130051a1dfccfa306e7fe279da1bc45f2f3642ed890a101adc80b847a1e713d7';
const double _tolerance = 1e-5;

void main() {
  final file = File(LocalVoiceSettings.intentModelAsset);

  test('the bundled model is run 3', () {
    expect(sha256.convert(file.readAsBytesSync()).toString(), _run3Hash);
  });

  test('every golden case gives the same decision as python', () {
    final engine = VoiceIntentEngine.fromFile(file.path);
    final golden = jsonDecode(File(_goldenPath).readAsStringSync()) as Map;
    final cases = golden['cases'] as List;
    expect(cases, isNotEmpty);

    for (final item in cases.cast<Map<String, dynamic>>()) {
      final raw = item['raw'] as String;
      final decision = engine.decide(raw);
      expect(
        [decision.text, decision.status, decision.reason, decision.intent],
        [item['text'], item['status'], item['reason'], item['intent']],
        reason: raw,
      );
      final actual = engine.probabilities(raw);
      (item['scores'] as Map<String, dynamic>).forEach((id, want) {
        expect(actual[id], closeTo(want as num, _tolerance), reason: raw);
      });
    }
  });
}
