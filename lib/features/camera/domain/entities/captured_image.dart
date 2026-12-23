import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class CapturedImage extends Equatable {
  const CapturedImage({
    required this.bytes,
    required this.capturedAt,
    this.nextFrames = const [],
    this.hasNextPage = false,
  });

  final Uint8List bytes;
  final DateTime capturedAt;

  /// Photos taken right after this one with the same tap
  final List<CapturedImage> nextFrames;

  /// True when the user wants to photograph one more page after this one
  final bool hasNextPage;

  int get sizeBytes => bytes.lengthInBytes;

  /// This photo and the ones that came with it
  List<CapturedImage> get frames => [this, ...nextFrames];

  CapturedImage withNextFrames(List<CapturedImage> frames) => CapturedImage(
    bytes: bytes,
    capturedAt: capturedAt,
    nextFrames: frames,
    hasNextPage: hasNextPage,
  );

  CapturedImage withNextPage() => CapturedImage(
    bytes: bytes,
    capturedAt: capturedAt,
    nextFrames: nextFrames,
    hasNextPage: true,
  );

  @override
  List<Object?> get props => [bytes, capturedAt, nextFrames, hasNextPage];
}
