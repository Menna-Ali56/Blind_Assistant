import '../../../../core/inference/mobile_action.dart';
import '../../domain/catalog/command_catalog.dart';
import '../../domain/entities/command_locale.dart';

KeywordGroup _cameraGroup(String id, List<String> ar, List<String> en) =>
    KeywordGroup(
      id: id,
      phrases: {CommandLocale.arEg: ar, CommandLocale.enUs: en},
    );

/// Camera feature keyword groups for voice commands
final List<KeywordGroup> cameraCommandKeywordGroups = [
  _cameraGroup(
    MobileAction.openCameraOcr.code,
    const ['اقرا', 'اقرا الورقة'],
    const ['read', 'read document'],
  ),
  _cameraGroup(
    MobileAction.openCameraCurrency.code,
    const ['عملة', 'فلوس'],
    const ['currency', 'money'],
  ),
  _cameraGroup(
    MobileAction.openCameraDescribe.code,
    const ['وصف المكان', 'ايه حواليا'],
    const ['describe scene', 'what is around me'],
  ),
  _cameraGroup(
    MobileAction.openCameraColor.code,
    const ['لون', 'ايه اللون'],
    const ['color', 'what color'],
  ),
  _cameraGroup(
    MobileAction.openCameraTrafficSign.code,
    const ['اشارة', 'لافتة'],
    const ['traffic sign', 'read sign'],
  ),
  _cameraGroup(
    MobileAction.openCameraObstacle.code,
    const ['عائق', 'في ايه قدامي'],
    const ['obstacle', 'what is ahead'],
  ),
  _cameraGroup(
    MobileAction.openCameraExpression.code,
    const ['تعبير الوش', 'ملامح'],
    const ['expression', 'face expression'],
  ),
  _cameraGroup(
    MobileAction.openCameraQr.code,
    const ['جوه المبنى', 'ملاحة داخلية'],
    const ['indoor', 'indoor navigation'],
  ),
];
