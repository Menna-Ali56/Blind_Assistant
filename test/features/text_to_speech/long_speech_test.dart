import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/spoken_text/spoken_text.dart';
import 'package:baseer/features/cane_disclaimer/presentation/texts/disclaimer_texts_ar.dart';
import 'package:baseer/features/text_to_speech/data/prepared_speech_files.dart';
import 'package:baseer/features/text_to_speech/text_to_speech.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sherpa_tts_fakes.dart';

const String _text = 'الأولى. الثانية؟ الثالثة';

void main() {
  late FakeWaveAudioPlayer player;
  late FakeFallbackChannel fallback;

  SherpaSpeechChannel channelOf(
    FakeTtsSynthesizer worker, {
    PreparedSpeechFiles? files,
  }) => SherpaSpeechChannel(
    sherpa: SherpaTtsDataSource(
      locatePaths: () async => fakePaths,
      startWorker: (_) async => worker,
      files: files,
    ),
    player: player = FakeWaveAudioPlayer(),
    fallback: fallback = FakeFallbackChannel(),
  );

  Future<void> speak(SherpaSpeechChannel channel, String text) => channel.speak(
    text,
    languageCode: AppLanguages.arabic,
    priority: OutputPriority.high,
  );

  test('the first sentence plays before the next one is ready', () async {
    final second = Completer<SherpaSynthesizedAudio>();
    final worker = FakeTtsSynthesizer(
      onSynthesize: (text, _) => text == spokenArabicOf('الثانية؟')
          ? second.future
          : Future.value(fakeAudio),
    );
    final run = speak(channelOf(worker), _text);
    await pumpEventQueue();
    expect(player.played, hasLength(1));
    second.complete(fakeAudio);
    await run;
    expect(worker.calls.map((call) => call.$1), [
      for (final part in ['الأولى.', 'الثانية؟', 'الثالثة'])
        spokenArabicOf(part),
    ]);
    expect(player.played, hasLength(3));
    expect(fallback.spoken, isEmpty);
  });

  test('the phone voice says only what is left after an error', () async {
    final worker = FakeTtsSynthesizer(
      onSynthesize: (text, _) async => text == spokenArabicOf('الثانية؟')
          ? throw const SpeechException()
          : fakeAudio,
    );
    await speak(channelOf(worker), _text);
    expect(player.played, hasLength(1));
    expect(fallback.spoken.single.$1, 'الثانية؟ الثالثة');
  });

  test('stop ends the whole text', () async {
    final channel = channelOf(FakeTtsSynthesizer());
    player.holdPlayback = Completer<void>();
    final run = speak(channel, _text);
    await pumpEventQueue();
    await channel.stop();
    await run;
    expect(player.played, hasLength(1));
    expect(fallback.spoken, isEmpty);
  });

  test('the safety notice is made in short pieces', () {
    final parts = speechSentencesOf(arabicDisclaimerTexts.announcement);
    expect(parts.length, greaterThan(arabicDisclaimerTexts.points.length));
    expect(parts.join(' '), arabicDisclaimerTexts.announcement);
  });

  test('a warning is made once and read from the phone next time', () async {
    final folder = await Directory.systemTemp.createTemp('prepared_speech');
    addTearDown(() => folder.delete(recursive: true));
    final files = PreparedSpeechFiles(folder: () async => folder);
    final real = encodeFloatPcmToWav(Float32List(2205), 22050);
    Future<FakeTtsSynthesizer> open(String text) async {
      final worker = FakeTtsSynthesizer(onSynthesize: (_, _) async => real);
      final channel = channelOf(worker, files: files);
      await channel.prepare([text], languageCode: AppLanguages.arabic);
      await speak(channel, text);
      return worker;
    }

    expect((await open('قف')).calls, hasLength(1));
    expect((await open('قف')).calls, isEmpty);
    expect(player.played.single, real.wav);

    final saved = folder.listSync(recursive: true).whereType<File>().single;
    await saved.writeAsBytes(real.wav.sublist(0, 100));
    expect((await open('قف')).calls, hasLength(1), reason: 'a cut file');
  });
}
