import 'bundled_asset_installer.dart';

/// Holds the shared bundled asset installers for voice and vision models
class BundledModelRegistry {
  const BundledModelRegistry({required this.voice, required this.vision});

  final BundledAssetInstaller voice;
  final BundledAssetInstaller vision;
}
