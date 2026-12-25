import '../core/audio/audio_module.dart';
import '../core/auth/auth_module.dart';
import '../core/auth/backend_auth_module.dart';
import '../core/di/di_module.dart';
import '../core/errors/errors_module.dart';
import '../core/execution/execution_module.dart';
import '../core/feedback/feedback_module.dart';
import '../core/models/bundled/bundled_models_module.dart';
import '../core/models/models_module.dart';
import '../core/network/network_module.dart';
import '../core/network/server_address_module.dart';
import '../core/output/output_module.dart';
import '../core/remote_tasks/remote_tasks_module.dart';
import '../core/storage/storage_module.dart';
import '../core/tasks/tasks_module.dart';
import '../features/camera/camera_module.dart';
import '../features/camera_capture/camera_capture_module.dart';
import '../features/cane_disclaimer/cane_disclaimer_module.dart';
import '../features/consent/consent_module.dart';
import '../features/currency/flow/currency_flow_module.dart';
import '../features/currency/recognition/currency_recognition_module.dart';
import '../features/navigation/flow/navigation_flow_module.dart';
import '../features/navigation/navigation_cloud_module.dart';
import '../features/navigation/navigation_screen_module.dart';
import '../features/object_detection/object_detection_module.dart';
import '../features/obstacle_warning/obstacle_warning_module.dart';
import '../features/ocr/flow/ocr_flow_module.dart';
import '../features/ocr/ocr_cloud_module.dart';
import '../features/ocr/quality_gate_module.dart';
import '../features/ocr/reading/reading_module.dart';
import '../features/ocr/recognition/ocr_recognition_module.dart';
import '../features/permissions/permissions_module.dart';
import '../features/qr_scanner/qr_scanner_module.dart';
import '../features/scene_description/scene_description_module.dart';
import '../features/settings/data/remote/backend_deletion_module.dart';
import '../features/settings/settings_module.dart';
import '../features/text_to_speech/text_to_speech_module.dart';
import '../features/theme/theme_module.dart';
import '../features/vision/vision_cloud_module.dart';
import '../features/voice_assistant/data/sherpa_module.dart';
import '../features/voice_assistant/detection_commands.dart';
import '../features/voice_assistant/guidance_commands.dart';
import '../features/voice_assistant/navigation_commands.dart';
import '../features/voice_assistant/ocr_commands.dart';
import '../features/voice_assistant/session_commands/session_commands_module.dart';
import '../features/voice_assistant/settings_commands/settings_commands.dart';
import '../features/voice_assistant/spotter_module.dart';
import '../features/voice_assistant/vision_commands/vision_commands_module.dart';
import '../features/voice_assistant/voice_assistant_module.dart';
import '../features/voice_assistant/voice_capture_module.dart';
import '../features/voice_assistant/voice_cloud_module.dart';
import '../features/voice_assistant/voice_interaction_module.dart';
import '../features/walking_route/walking_route_module.dart';
import 'backend_remotes_module.dart';
import 'environment_module.dart';
import 'model_updates_module.dart';
import 'navigation_module.dart';
import 'safety_module.dart';

const List<DiModule> appModules = [
  ErrorsModule(),

  // Text to Speech must be registered before OutputModule
  TextToSpeechModule(),
  OutputModule(),

  FeedbackModule(),
  ServerAddressModule(),
  BackendAuthModule(),
  AuthModule(),
  NetworkModule(),
  ModelsModule(),
  RemoteTasksModule(),
  StorageModule(),
  ThemeModule(),
  PermissionsModule(),
  CameraModule(),
  CameraCaptureModule(),
  BackendRemotesModule(),
  ConsentModule(),
  CaneDisclaimerModule(),

  // register this before ExecutionModule because it reads
  // the local model catalog it provides
  OcrRecognitionModule(),
  CurrencyRecognitionModule(),
  ExecutionModule(),
  EnvironmentModule(),
  ModelUpdatesModule(),
  NavigationModule(),
  TasksModule(),
  QualityGateModule(),
  BackendDeletionModule(),
  SettingsModule(),

  VoiceAssistantModule(),
  NavigationCommandsModule(),
  SettingsCommandsModule(),
  ReadingModule(),
  OcrCloudModule(),
  VisionCloudModule(),
  OcrFlowModule(),
  OcrCommandsModule(),
  DetectionCommandsModule(),
  GuidanceCommandsModule(),
  SessionCommandsModule(),
  VisionCommandsModule(),
  SceneDescriptionModule(),
  BundledModelsModule(),
  ObjectDetectionModule(),
  ObstacleWarningModule(),
  NavigationCloudModule(),
  NavigationFlowModule(),
  NavigationScreenModule(),
  WalkingRouteModule(),
  QrScannerModule(),
  SafetyModule(),

  SherpaModule(),
  SpotterModule(),
  AudioModule(),
  VoiceCaptureModule(),
  VoiceCloudModule(),
  VoiceInteractionModule(),
  CurrencyFlowModule(),
];
