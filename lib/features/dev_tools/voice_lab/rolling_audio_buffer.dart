import 'dart:math';
import 'dart:typed_data';

class RollingAudioBuffer {
  RollingAudioBuffer({required int capacitySamples})
    : assert(capacitySamples > 0),
      _capacity = capacitySamples,
      _ring = Float32List(capacitySamples);

  final int _capacity;
  final Float32List _ring;
  int _totalWritten = 0;

  int get totalWritten => _totalWritten;

  int get headIndex => max(0, _totalWritten - _capacity);

  void push(Float32List samples) {
    final len = samples.length;
    if (len == 0) return;
    if (len >= _capacity) {
      final offset = len - _capacity;
      _totalWritten += offset;
      for (var i = 0; i < _capacity; i++) {
        _ring[(_totalWritten + i) % _capacity] = samples[offset + i];
      }
      _totalWritten += _capacity;
      return;
    }
    for (var i = 0; i < len; i++) {
      _ring[(_totalWritten + i) % _capacity] = samples[i];
    }
    _totalWritten += len;
  }

  Float32List slicePadded({
    required int startSample,
    required int rawLength,
    required int padSamples,
    required int maxSamples,
  }) {
    final availStart = headIndex;
    final availEnd = _totalWritten;
    if (availEnd <= availStart || maxSamples <= 0) return Float32List(0);

    final safeRaw = max(0, rawLength);
    final coreStart = startSample.clamp(availStart, availEnd);
    final coreEnd = (startSample + safeRaw).clamp(coreStart, availEnd);

    int paddedStart;
    int paddedEnd;
    if (coreEnd - coreStart >= maxSamples) {
      paddedStart = coreStart;
      paddedEnd = coreStart + maxSamples;
    } else {
      paddedStart = max(availStart, coreStart - max(0, padSamples));
      paddedEnd = min(availEnd, coreEnd + max(0, padSamples));
      if (paddedEnd - paddedStart > maxSamples) {
        paddedEnd = paddedStart + maxSamples;
      }
    }

    final count = max(0, paddedEnd - paddedStart);
    final out = Float32List(count);
    for (var i = 0; i < count; i++) {
      out[i] = _ring[(paddedStart + i) % _capacity];
    }
    return out;
  }

  void reset() => _totalWritten = 0;
}
