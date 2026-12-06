import 'dart:typed_data';

import 'package:baseer/core/audio/audio_format.dart';
import 'package:baseer/core/audio/pcm_wav.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/features/voice_assistant/data/remote/voice_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/network/contract_files.dart';
import '../../../core/network/route_adapter.dart';

const int _pcmBytes = 3200;

void main() {
  test('transcribe sends the wav file and the language', () async {
    final adapter = RouteAdapter({
      ApiPaths.transcribe: [
        RouteReply(200, {
          'success': true,
          'data': readNamedFixture('success', 'voice_transcribe'),
        }),
      ],
    });
    final api = VoiceApi(Dio()..httpClientAdapter = adapter);

    final result = await api.transcribe(
      AudioClip(Uint8List(_pcmBytes)),
      locale: 'ar-EG',
      cancel: TaskCancelToken(),
    );
    final form = adapter.to(ApiPaths.transcribe).single.data! as FormData;
    final file = form.files.single;

    expect(form.fields.single.key, VoiceKeys.language);
    expect(form.fields.single.value, 'ar-EG');
    expect(file.key, VoiceKeys.audio);
    expect(file.value.filename, VoiceKeys.fileName);
    expect(file.value.contentType?.mimeType, VoiceKeys.wavMime);
    expect(file.value.length, _pcmBytes + PcmWav.headerBytes);
    expect(result.transcript, isNotEmpty);
  });

  test('command sends the transcript as user speech', () async {
    final adapter = RouteAdapter({
      ApiPaths.voiceCommand: [
        RouteReply(200, {
          'success': true,
          'data': readNamedFixture('success', 'voice_command'),
        }),
      ],
    });
    final api = VoiceApi(Dio()..httpClientAdapter = adapter);

    final result = await api.command(
      'hello',
      locale: 'en-US',
      cancel: TaskCancelToken(),
    );

    expect(adapter.to(ApiPaths.voiceCommand).single.data, {
      VoiceKeys.speech: 'hello',
      VoiceKeys.language: 'en-US',
    });
    expect(result.action, isNotNull);
  });
}
