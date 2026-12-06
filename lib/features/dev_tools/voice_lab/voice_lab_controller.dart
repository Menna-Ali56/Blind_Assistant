import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

import 'texts/voice_lab_texts.dart';
import 'voice_lab_model_paths.dart';
import 'voice_lab_models.dart';
import 'voice_lab_pipeline.dart';
import 'voice_lab_worker_messages.dart';

class VoiceLabController extends ChangeNotifier {
  VoiceLabController({this.inventoryLoader}) {
    _pipeline = VoiceLabPipeline(
      onModelLoaded: _onModelLoaded,
      onSpeechChanged: _onSpeechChanged,
      onSegmentDecoded: _onDecoded,
      onError: _setError,
    );
  }

  final Future<VoiceLabModelInventory> Function()? inventoryLoader;
  late final VoiceLabPipeline _pipeline;
  VoiceLabModelInventory? inventory;
  int? loadTimeMs;
  VoiceLabRssSnapshot rss = VoiceLabRssSnapshot.now();
  bool loading = true,
      speaking = false,
      micDenied = false,
      micPermanent = false;
  String? statusOverride, errorDetail;
  final List<VoiceLabTranscriptEntry> entries = [];

  bool get isReady => _pipeline.isReady && !loading;
  bool get isRecording => _pipeline.isRecording;

  Future<void> init(VoiceLabTexts texts) async {
    await checkMic(false);
    final inv = await (inventoryLoader ?? VoiceLabModelPaths.inspect)();
    inventory = inv;
    loading = false;
    notifyListeners();
    await _loadModel(inv, texts);
  }

  Future<bool> checkMic(bool request) async {
    var status = await Permission.microphone.status;
    if (!status.isGranted && request) {
      status = await Permission.microphone.request();
    }
    micDenied = !status.isGranted;
    micPermanent = status.isPermanentlyDenied;
    notifyListeners();
    return status.isGranted;
  }

  Future<void> _loadModel(
    VoiceLabModelInventory inv,
    VoiceLabTexts texts,
  ) async {
    final missing = inv.firstMissingFile;
    if (missing != null) {
      loadTimeMs = null;
      statusOverride = texts.missingFileMessage(missing, inv.modelsDir);
      return notifyListeners();
    }
    loading = true;
    statusOverride = texts.loadingModel;
    notifyListeners();
    try {
      await _pipeline.loadModel(
        modelPath: inv.asrModelPath,
        tokensPath: inv.asrTokensPath,
        sileroVadPath: inv.sileroVadPath,
      );
      loading = false;
      statusOverride = texts.readyStatus;
      rss = VoiceLabRssSnapshot.now();
    } catch (error) {
      loading = false;
      statusOverride = texts.modelLoadError('$error');
    }
    notifyListeners();
  }

  Future<void> toggleRecording(VoiceLabTexts texts) async {
    if (_pipeline.isRecording) {
      await _pipeline.stopRecording();
      speaking = false;
      statusOverride = texts.stoppedStatus;
      return notifyListeners();
    }
    if (await checkMic(true)) {
      await _pipeline.startRecording();
      statusOverride = texts.listeningStatus;
      notifyListeners();
    }
  }

  void _onModelLoaded(int ms) {
    loadTimeMs = ms;
    rss = VoiceLabRssSnapshot.now();
    notifyListeners();
  }

  void _onSpeechChanged(bool sp) {
    speaking = sp;
    notifyListeners();
  }

  void _setError(String err) {
    errorDetail = err;
    rss = VoiceLabRssSnapshot.now();
    notifyListeners();
  }

  void _onDecoded(SegmentDecodedMsg seg) {
    rss = VoiceLabRssSnapshot.now();
    final rtf = seg.durationSec > 0
        ? (seg.decodeMs / 1000.0) / seg.durationSec
        : 0.0;
    entries.insert(
      0,
      VoiceLabTranscriptEntry(
        timestamp: DateTime.now(),
        text: seg.text,
        durationSec: seg.durationSec,
        decodeMs: seg.decodeMs,
        rtf: rtf,
      ),
    );
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_pipeline.dispose());
    super.dispose();
  }
}
