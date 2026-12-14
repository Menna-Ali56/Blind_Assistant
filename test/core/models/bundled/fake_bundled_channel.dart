import 'dart:async';
import 'dart:io';

import 'package:baseer/core/errors/handlers/error_logger.dart';
import 'package:baseer/core/models/bundled/bundled_asset_channel.dart';
import 'package:baseer/core/models/bundled/bundled_asset_spec.dart';

class FakeBundledChannel implements BundledAssetChannel {
  FakeBundledChannel({required this.requiredFile, this.version, this.gate});

  final String requiredFile;
  final Completer<void>? gate;
  final List<String> events = [];
  String? version;
  bool shouldFailCopy = false;
  int copyCalls = 0;

  @override
  Future<String?> readText(String assetPath) async => version;

  @override
  Future<void> copyFolder({
    required String assetPath,
    required String targetPath,
  }) async {
    copyCalls++;
    events.add('copy_start');
    if (gate != null) await gate!.future;
    await Directory(targetPath).create(recursive: true);
    if (shouldFailCopy) throw const FileSystemException('copy failed');
    await File('$targetPath/$requiredFile').writeAsString('data');
    events.add('copy_done');
  }
}

class CountingErrorLogger extends ErrorLogger {
  int count = 0;

  @override
  void log(
    Object error,
    StackTrace stackTrace, {
    String? context,
    String? code,
    Map<String, Object?> fields = const {},
  }) => count++;
}

BundledAssetSpec specWithRoot(BundledAssetSpec base, Directory root) =>
    BundledAssetSpec(
      assetFolder: base.assetFolder,
      targetSubfolder: base.targetSubfolder,
      requiredFile: base.requiredFile,
      targetRoot: () async => root,
      logContext: base.logContext,
    );
