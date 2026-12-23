import 'dart:typed_data';

const int _headerBytes = 44;
const int _bytesPerSecondAt = 28;
const int _riff = 0x52494646;

/// Playing time of a plain wav file, null when the file is cut or not a wav
Duration? wavDurationOf(Uint8List wav) {
  if (wav.length <= _headerBytes) return null;
  final header = ByteData.sublistView(wav);
  final perSecond = header.getUint32(_bytesPerSecondAt, Endian.little);
  final declared = header.getUint32(_headerBytes - 4, Endian.little);
  final audio = wav.length - _headerBytes;
  if (header.getUint32(0) != _riff || perSecond == 0 || declared != audio) {
    return null;
  }
  return Duration(
    microseconds: audio * Duration.microsecondsPerSecond ~/ perSecond,
  );
}
