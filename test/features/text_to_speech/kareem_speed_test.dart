import 'dart:io';

import 'package:baseer/core/spoken_text/spoken_text.dart';
import 'package:baseer/features/settings/domain/entities/app_settings.dart';
import 'package:baseer/features/settings/domain/speech_rates.dart';
import 'package:baseer/features/text_to_speech/data/sherpa_tts_isolate.dart';
import 'package:baseer/features/text_to_speech/text_to_speech.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

const String _voice = 'android/app/src/main/assets/piper';
const List<String> _sentences = [
  'الكاميرا جاهزة. أمسك الهاتف بثبات ووجهه نحو النص.',
  'حدثت مشكلة في الخادم. حاول مرة أخرى.',
  'لم أجد أي نص في الصورة.',
];

/// The voice itself varies by a few parts in a hundred, a step that is heard
/// is far above that
const double _heardStep = 1.15;

/// The voice files are not in git, so a machine without them skips this
String? _nativeLibrary() {
  final cache = Directory(
    '${Platform.environment['HOME']}/.pub-cache/hosted/pub.dev',
  );
  final version = RegExp(
    r'  sherpa_onnx_linux:[\s\S]*?version: "([^"]+)"',
  ).firstMatch(File('pubspec.lock').readAsStringSync())?[1];
  final folder = '${cache.path}/sherpa_onnx_linux-$version/linux/x64';
  final ready =
      Directory(folder).existsSync() && File('$_voice/tokens.txt').existsSync();
  return ready ? folder : null;
}

void main() {
  final library = _nativeLibrary();

  test('each speed changes the real length of the speech of Kareem', () {
    sherpa.initBindings(library);
    final kareem = openKareem(
      const SherpaTtsPaths(
        model: '$_voice/ar_JO-kareem-medium.onnx',
        tokens: '$_voice/tokens.txt',
        dataDir: '$_voice/espeak-ng-data',
      ),
    );
    double secondsAt(VoiceRate rate) =>
        [
          for (final text in _sentences)
            sayWithKareem(
              kareem,
              spokenArabicOf(text),
              SpeechRates.of(rate),
            ).duration.inMilliseconds,
        ].reduce((a, b) => a + b) /
        Duration.millisecondsPerSecond;

    final slow = secondsAt(VoiceRate.slow);
    final normal = secondsAt(VoiceRate.normal);
    final fast = secondsAt(VoiceRate.fast);
    kareem.free();
    printOnFailure('slow $slow normal $normal fast $fast');
    expect(slow / normal, greaterThan(_heardStep));
    expect(normal / fast, greaterThan(_heardStep));
  }, skip: library == null ? 'the voice files are not on this machine' : false);
}
