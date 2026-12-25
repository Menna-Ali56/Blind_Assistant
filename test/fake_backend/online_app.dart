import 'dart:async';
import 'dart:io';

import 'package:baseer/core/consent/consent.dart';
import 'package:baseer/core/network/api_config.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app/app_harness.dart';
import 'fake_backend.dart';
import 'local_network.dart';

/// The real app talking to the fake server over a real connection
class OnlineApp {
  OnlineApp(this.server, this.app);

  final FakeBackend server;
  final AppHarness app;

  static Future<OnlineApp> start(WidgetTester tester) async {
    final server = (await tester.runAsync(FakeBackend.start))!;
    final before = HttpOverrides.current;
    HttpOverrides.global = LocalNetwork(server.port);
    addTearDown(() => HttpOverrides.global = before);
    final app = AppHarness(
      serverUrl: ApiConfig.baseUrl.isEmpty ? 'https://backend.test' : null,
      isOnline: true,
      consents: ConsentScope.values.toSet(),
    );
    await app.start(tester);
    return OnlineApp(server, app);
  }

  /// Gives the connection real time and the screen its own time in turns
  Future<void> until(WidgetTester tester, bool Function() isDone) async {
    for (var turn = 0; turn < 500 && !isDone(); turn++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(isDone(), isTrue, reason: 'asked ${server.asked}');
  }

  /// Runs [work] while the connection and the timers of the app both move on
  Future<void> run(WidgetTester tester, Future<void> Function() work) async {
    Object? problem;
    var isDone = false;
    unawaited(
      work()
          .catchError((Object error) => problem = error)
          .whenComplete(() => isDone = true),
    );
    await until(tester, () => isDone);
    expect(problem, isNull, reason: 'asked ${server.asked}');
  }

  Future<void> stop(WidgetTester tester) async {
    expect(server.problems, isEmpty);
    await app.stop(tester);
    await tester.runAsync(server.stop);
  }
}
