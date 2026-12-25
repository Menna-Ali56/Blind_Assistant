import 'dart:io';

import 'package:baseer/core/inference/inference_results.dart';
import 'package:flutter_test/flutter_test.dart';

import '../inference/local_voice_fixture.dart';
import 'contract_files.dart';

const _version = '1.2.0';

/// Codes the backend sends that the AI server copy does not list yet
const _backendOnly = {
  'ERR_CONSENT_REQUIRED',
  'ERR_AUDIO_TOO_LARGE',
  'ERR_NO_SPEECH_DETECTED',
};

void main() {
  test('the app copy is the version of the AI server', () {
    final text = File('$contractsDir/contract-version.txt').readAsStringSync();
    final codes = readContract('error-codes.json')! as Map;

    expect(text.trim(), _version);
    expect(codes['contractVersion'], _version);
  });

  test('the codes of the backend stay in the app copy', () {
    final codes = errorCodeRows().map((row) => row['code']).toSet();
    expect(codes, containsAll(_backendOnly));
  });

  test('local voice fixtures carry the status in their name', () {
    for (final status in localVoiceStatuses) {
      final fixture = readNamedFixture('success', 'local_voice_$status.json');
      expect(localVoice(fixture).status, status);
    }
  });

  test('the new optional fields do not break the older parsers', () {
    final scene = readNamedFixture('success', 'scene_description');
    final ocr = readNamedFixture('success', 'ocr.json');

    expect(scene['status'], 'ok');
    expect(SceneDescriptionResult.fromJson(scene).description, isNotEmpty);
    expect(ocr['blocks'], isNotEmpty);
    expect(OcrResult.fromJson(ocr).extractedText, isNotEmpty);
  });
}
