import 'package:baseer/features/object_detection/domain/entities/object_mention.dart';
import 'package:baseer/features/obstacle_warning/domain/entities/warning_level.dart';
import 'package:baseer/features/obstacle_warning/presentation/texts/obstacle_texts_ar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('near follows the thing it belongs to', () {
    String danger(String label) => arabicObstacleTexts.sentences(
      WarningLevel.danger,
      [arabicObstacleTexts.labels.indexOf(label)],
      ObjectSide.ahead,
    ).single;
    expect(danger('كرسي'), 'قف، كرسي قريب أمامك');
    expect(danger('سيارة'), 'قف، سيارة قريبة أمامك');
    expect(danger('موتوسيكل'), 'قف، موتوسيكل قريب أمامك');
    expect(danger('عمود'), 'قف، عمود قريب أمامك');
  });
}
