import 'package:equatable/equatable.dart';

import '../../domain/entities/object_mention.dart';
import 'detection_stage.dart';

class LiveDetectionState extends Equatable {
  const LiveDetectionState({
    this.stage = DetectionStage.idle,
    this.mentions = const [],
    this.paused = false,
  });

  final DetectionStage stage;
  final List<ObjectMention> mentions;

  /// Only means something while [stage] is running
  final bool paused;

  @override
  List<Object?> get props => [stage, mentions, paused];
}
