import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:baseer/features/text_to_speech/text_to_speech.dart';
import 'package:flutter_test/flutter_test.dart';

/// A phone player whose orders take time, as on a real phone
class _SlowPlayer implements AudioPlayer {
  final StreamController<void> done = StreamController<void>.broadcast();
  final List<String> orders = [];
  bool sounding = false;
  Completer<void>? gate;

  Future<void> _order(String name, {required bool sounds}) async {
    await (gate?.future ?? Future<void>.value());
    orders.add(name);
    sounding = sounds;
  }

  @override
  Stream<void> get onPlayerComplete => done.stream;

  @override
  Future<void> setAudioContext(AudioContext ctx) async {}

  @override
  Future<void> stop() => _order('stop', sounds: false);

  @override
  Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) => _order('play', sounds: true);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final Uint8List _wav = Uint8List.fromList(const [1, 2]);
const Duration _long = Duration(minutes: 1);

void main() {
  late _SlowPlayer phone;
  late AudioplayersWavePlayer player;

  setUp(() => player = AudioplayersWavePlayer(player: phone = _SlowPlayer()));

  test('a stop while the clip is starting leaves nothing sounding', () async {
    phone.gate = Completer<void>();
    final playing = player.play(_wav, duration: _long);
    await pumpEventQueue();
    final stopping = player.stop();
    phone.gate!.complete();
    await Future.wait([playing, stopping]);
    await pumpEventQueue();
    expect(phone.sounding, isFalse);
    expect(phone.orders, isNot(contains('play')));
  });

  test('a stop after the start silences the clip', () async {
    final playing = player.play(_wav, duration: _long);
    await pumpEventQueue();
    expect(phone.sounding, isTrue);
    await player.stop();
    await playing;
    expect(phone.sounding, isFalse);
  });

  test('a clip ends when the phone says so', () async {
    var ended = false;
    final playing = player
        .play(_wav, duration: _long)
        .then((_) => ended = true);
    await pumpEventQueue();
    expect(ended, isFalse);
    phone.done.add(null);
    await playing;
    expect(ended, isTrue);
  });
}
