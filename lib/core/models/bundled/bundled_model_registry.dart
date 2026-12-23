import 'bundled_asset_installer.dart';

/// Holds the shared bundled asset installers for the bundled models
class BundledModelRegistry {
  const BundledModelRegistry({
    required this.voice,
    required this.vision,
    required this.currency,
    required this.ocr,
  });

  final BundledAssetInstaller voice;
  final BundledAssetInstaller vision;
  final BundledAssetInstaller currency;
  final BundledAssetInstaller ocr;
}
