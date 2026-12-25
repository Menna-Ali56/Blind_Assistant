import 'dart:io';

import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/di/injector.dart';
import 'package:baseer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'app_screen_list.dart';
import 'screen_checks.dart';

const List<String> _weights = ['Regular', 'Medium', 'Bold', 'Black'];

const Map<String, Size> _sizes = {
  'small phone': Size(320, 568),
  'phone': Size(360, 740),
  'phone on its side': Size(740, 360),
  'tablet': Size(800, 1280),
};

/// The font of a real phone comes with the Flutter tools
Future<void> _loadPhoneFont() async {
  final tools = Platform.environment['FLUTTER_ROOT'];
  final folder = '$tools/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final weight in _weights) {
    final bytes = File('$folder/Roboto-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadPhoneFont);

  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    for (final scale in const [1.0, 2.0]) {
      testWidgets('no word is cut or broken on a $name at size $scale', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final app = AppHarness();
        await app.start(tester);
        await sl<SettingsCubit>().changeLanguage(AppLanguage.english);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final problems = <String>[];
        for (final MapEntry(key: path, value: extra) in appScreens.entries) {
          await app.open(tester, path, extra: extra);
          final cut = cutTexts(tester, barsToo: true);
          if (cut.isNotEmpty) problems.add('$path cut $cut');
          final tall = tallTitles(tester);
          if (tall.isNotEmpty) problems.add('$path tall $tall');
          final broken = brokenWords(tester);
          if (broken.isNotEmpty) problems.add('$path broken $broken');
        }
        await app.stop(tester);
        expect(problems, isEmpty);
      });
    }
  }
}
