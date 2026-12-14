import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../../../core/errors/handlers/error_logger.dart';
import 'cache_codec.dart';
import 'cache_settings.dart';
import 'cache_snapshot.dart';

typedef CacheDirectoryLookup = Future<Directory> Function();

/// Reads writes and deletes the atomic navigation cache file
class CacheFileStore {
  const CacheFileStore({
    this.directory = getApplicationSupportDirectory,
    this.codec = const CacheCodec(),
    this.logger = const ErrorLogger(),
  });

  final CacheDirectoryLookup directory;
  final CacheCodec codec;
  final ErrorLogger logger;

  Future<CacheSnapshot> read() async {
    try {
      final file = await _cacheFile();
      if (!await file.exists()) return CacheSnapshot.empty;
      final decoded = codec.decode(await file.readAsString());
      if (decoded != null) return decoded;
      await file.delete();
      return CacheSnapshot.empty;
    } catch (error, stackTrace) {
      logger.log(error, stackTrace, context: CacheSettings.logContext);
      return CacheSnapshot.empty;
    }
  }

  Future<void> write(CacheSnapshot snapshot) async {
    final file = await _cacheFile();
    await file.parent.create(recursive: true);
    final temp = File('${file.path}${CacheSettings.tempSuffix}');
    await temp.writeAsString(codec.encode(snapshot), flush: true);
    await temp.rename(file.path);
  }

  Future<void> clear() async {
    final file = await _cacheFile();
    if (await file.exists()) await file.delete();
  }

  Future<File> _cacheFile() async {
    final root = await directory();
    return File(
      '${root.path}${Platform.pathSeparator}${CacheSettings.fileName}',
    );
  }
}
