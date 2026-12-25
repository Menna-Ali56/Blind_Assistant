import 'dart:async';

import 'package:baseer/features/object_detection/presentation/cubit/detection_loop.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an older run ends when a new one starts', () async {
    final loop = DetectionLoop(maxFailures: 1, pause: Duration.zero);
    final slow = Completer<void>();
    var firstSteps = 0;
    var secondSteps = 0;
    var active = true;

    final first = loop.run(
      isActive: () => active,
      step: () {
        firstSteps++;
        return slow.future;
      },
      onFail: (_, _) {},
    );
    final second = loop.run(
      isActive: () => active,
      step: () async {
        if (++secondSteps == 3) active = false;
      },
      onFail: (_, _) {},
    );
    slow.complete();
    await Future.wait([first, second]);

    expect(firstSteps, 1);
    expect(secondSteps, 3);
  });
}
