import 'dart:io';

import 'package:baseer/core/execution/feature_switches.dart';
import 'package:baseer/features/permissions/permissions.dart';
import 'package:baseer/features/settings/domain/wake_word_settings.dart';
import 'package:flutter_test/flutter_test.dart';

final RegExp _arabic = RegExp('[\u0600-\u06FF]');
final RegExp _comment = RegExp(r'(^|\s)//.*');

/// Files that exist to hold words the user says or hears
final RegExp _wordFiles = RegExp(
  '/texts/|_texts_|keywords|settings_strings|error_messages|local_voice_settings',
);

List<File> _dartFiles() => Directory('lib')
    .listSync(recursive: true)
    .whereType<File>()
    .where((file) => file.path.endsWith('.dart'))
    .toList();

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('user words live in the texts files only', () {
    final wrong = [
      for (final file in _dartFiles())
        if (!_wordFiles.hasMatch(file.path) &&
            _arabic.hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(wrong, isEmpty);
  });

  test('no comment is written in Arabic', () {
    final wrong = [
      for (final file in _dartFiles())
        for (final match in _comment.allMatches(file.readAsStringSync()))
          if (_arabic.hasMatch(match[0]!)) '${file.path} ${match[0]}',
    ];
    expect(wrong, isEmpty);
  });

  test('no code file is longer than the team limit', () {
    final long = [
      for (final file in _dartFiles())
        if (file.readAsLinesSync().length > 150) file.path,
    ];
    expect(long, isEmpty);
  });

  test('every package comes from inside the repository', () {
    final paths = RegExp(
      r'^\s+path: (.+)$',
      multiLine: true,
    ).allMatches(_read('pubspec.yaml')).map((match) => match[1]!.trim());
    for (final path in paths) {
      expect(path, startsWith('packages/'));
      expect(Directory(path).existsSync(), isTrue, reason: path);
    }
  });

  test('location is declared only for a build with walking routes', () {
    expect(
      PermissionKind.askedAtStart,
      isNot(contains(PermissionKind.location)),
    );
    expect(
      _read('android/app/src/main/AndroidManifest.xml'),
      isNot(contains('LOCATION')),
    );
    expect(
      _read('android/app/build.gradle.kts'),
      contains('if (hasWalkingRoutes) {'),
    );
  });

  test('a release is never signed with the debug key or open to http', () {
    final gradle = _read('android/app/build.gradle.kts');
    final release = gradle.substring(gradle.indexOf('\n        release {'));
    expect(gradle, isNot(contains('getByName("debug")')));
    expect(release, contains('manifestPlaceholders["cleartext"] = "false"'));
    expect(
      _read('android/app/src/main/AndroidManifest.xml'),
      contains('android:allowBackup="false"'),
    );
  });

  test('no camera photo or photo dump tool is in the repository', () {
    final photos = Directory(
      '.',
    ).listSync().where((item) => RegExp(r'\.(jpe?g|png)$').hasMatch(item.path));
    expect(photos, isEmpty);
    expect(_dartFiles().where((f) => f.path.contains('dump')), isEmpty);
  });

  test('no code can send an obstacle photo to the server', () {
    final senders = [
      for (final file in _dartFiles())
        if (RegExp(
          'ObstacleCloud|/vision/obstacles',
        ).hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(senders, isEmpty);
  });

  test('widgets that no screen uses stay deleted', () {
    final unused = [
      for (final file in _dartFiles())
        if (RegExp(
          'ErrorRetryView|QualityRetakeButton',
        ).hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(unused, isEmpty);
  });

  test('waiting times are named constants and not loose numbers', () {
    final loose = RegExp(
      r'^(?!.*static const).*Duration\(\w+: \d',
      multiLine: true,
    );
    final wrong = [
      for (final file in _dartFiles())
        if (!RegExp('/dev_tools/').hasMatch(file.path) &&
            loose.hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(wrong, isEmpty);
  });

  test('the wake word and the waiting features are off by default', () {
    expect(WakeWordSettings.included, isFalse);
    expect(FeatureSwitches.photoQuestions, isFalse);
    expect(FeatureSwitches.walkingRoutes, isFalse);
    expect(FeatureSwitches.openVoiceQuestions, isFalse);
  });

  test('no made up answer lives in the app', () {
    final fakes = [
      for (final file in _dartFiles())
        if (RegExp(r'class (Demo|Fake|Mock)').hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(fakes, isEmpty);
  });
}
