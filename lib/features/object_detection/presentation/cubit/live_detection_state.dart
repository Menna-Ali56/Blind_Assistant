import 'package:equatable/equatable.dart';

import '../../contracts/detection_controller.dart';
import '../../domain/entities/object_mention.dart';
import 'detection_stage.dart';

export 'detection_stage.dart';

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

  DetectionStatus get status => switch (stage) {
    DetectionStage.idle || DetectionStage.loading => DetectionStatus.starting,
    DetectionStage.running =>
      paused ? DetectionStatus.paused : DetectionStatus.running,
    DetectionStage.modelMissing ||
    DetectionStage.failed ||
    DetectionStage.stopped => DetectionStatus.stopped,
  };

  LiveDetectionState withPaused(bool value) =>
      LiveDetectionState(stage: stage, mentions: mentions, paused: value);

  @override
  List<Object?> get props => [stage, mentions, paused];
}
