import 'dart:typed_data';

import '../../../core/feedback/wav_writer.dart';
import 'data_sources/sherpa_tts_data_source.dart';
import 'sherpa_tts_settings.dart';

/// Encodes mono float samples to WAV audio and duration
SherpaSynthesizedAudio encodeFloatPcmToWav(Float32List samples, int rate) {
  if (samples.isEmpty || rate <= 0) return SherpaSynthesizedAudio.empty;
  final writer = WavWriter(rate: rate, sampleCount: samples.length);
  for (final s in samples) {
    final clamped = s.clamp(
      SherpaTtsSettings.minSample,
      SherpaTtsSettings.maxSample,
    );
    writer.sample((clamped * SherpaTtsSettings.pcmMax).round());
  }
  final ms = (samples.length * SherpaTtsSettings.msPerSecond / rate).round();
  return SherpaSynthesizedAudio(
    wav: writer.bytes,
    duration: Duration(milliseconds: ms),
  );
}
