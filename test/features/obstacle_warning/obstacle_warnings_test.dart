import 'package:baseer/core/output/output.dart';
import 'package:baseer/features/obstacle_warning/data/obstacle_settings.dart';
import 'package:baseer/features/obstacle_warning/data/warning_log.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/pick_warning.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/rate_obstacle.dart';
import 'package:baseer/features/obstacle_warning/domain/usecases/warning_filter.dart';
import 'package:baseer/features/obstacle_warning/obstacle_warnings.dart';
import 'package:baseer/features/obstacle_warning/presentation/obstacle_voice.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/output/output_test_support.dart';
import 'obstacle_test_support.dart';

void main() {
  const english = 'en';
  const rules = ObstacleSettings.rules;
  late RecordingOutputChannel channel;
  late FakeGate gate;
  late ObstacleWarnings warnings;
  final logged = <String>[];

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  setUp(() {
    logged.clear();
    channel = RecordingOutputChannel();
    gate = FakeGate();
    warnings = ObstacleWarnings(
      pick: const PickWarning(RateObstacle(rules)),
      filter: WarningFilter(ObstacleSettings.repeat),
      log: WarningLog(nameOf: (id) => '$id', write: logged.add),
      voice: ObstacleVoice(
        output: OutputCoordinator(channel),
        languageCode: () => english,
      ),
      gate: gate,
    );
  });

  test('a close obstacle ahead is critical with heavy haptic', () async {
    warnings.onFrame([box(height: rules.dangerSize)]);
    await settle();
    expect(channel.spoken, ['Stop, person close ahead']);
    expect(channel.priorities, [OutputPriority.critical]);
    expect(channel.haptics, [OutputHaptic.heavy]);
  });

  test(
    'the voice says a thing that stays only once and logs it once',
    () async {
      for (var i = 0; i < 30; i++) {
        warnings.onFrame([box(height: rules.dangerSize)]);
        await settle();
      }
      expect(channel.spoken, hasLength(1));
      expect(logged, hasLength(1));
    },
  );

  test('nothing is spoken while the gate is closed', () {
    gate.isOpen = false;
    warnings.onFrame([box(height: rules.dangerSize)]);
    expect(channel.spoken, isEmpty);
  });

  test('an empty frame never says the path is clear', () async {
    for (var i = 0; i < ObstacleSettings.repeat.fartherFrames; i++) {
      warnings.onFrame(const []);
    }
    await settle();
    expect(channel.spoken, isEmpty);
  });

  test('stop drops the pending warning', () async {
    warnings.onFrame([box(height: rules.dangerSize)]);
    warnings.stop();
    await settle();
    expect(channel.stops, greaterThan(0));
  });
}
