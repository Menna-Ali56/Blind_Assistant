import '../execution/execution_feature.dart';
import 'consent_scope.dart';

ConsentScope? consentScopeOf(ExecutionFeature feature) => switch (feature) {
  ExecutionFeature.currency ||
  ExecutionFeature.signOcr ||
  ExecutionFeature.expiryDate ||
  ExecutionFeature.documentReading ||
  ExecutionFeature.sceneDescription ||
  ExecutionFeature.visualQuestion => ConsentScope.imageUpload,
  ExecutionFeature.conversationalAsr => ConsentScope.audioUpload,
  ExecutionFeature.walkingRoute => ConsentScope.walkLocation,
  // indoor routes send a scanned place code and never the phone position
  ExecutionFeature.route ||
  ExecutionFeature.obstacleAwareness ||
  ExecutionFeature.voiceCommand => null,
};
