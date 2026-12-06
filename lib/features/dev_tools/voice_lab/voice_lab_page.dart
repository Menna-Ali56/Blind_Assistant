import 'dart:async';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'texts/voice_lab_texts.dart';
import 'texts/voice_lab_texts_lookup.dart';
import 'voice_lab_body.dart';
import 'voice_lab_controller.dart';
import 'voice_lab_models.dart';

class VoiceLabPage extends StatefulWidget {
  const VoiceLabPage({super.key, this.inventoryLoader});

  final Future<VoiceLabModelInventory> Function()? inventoryLoader;

  @override
  State<VoiceLabPage> createState() => _VoiceLabPageState();
}

class _VoiceLabPageState extends State<VoiceLabPage> {
  late final VoiceLabController _controller;

  VoiceLabTexts get _texts =>
      voiceLabTextsFor(Localizations.localeOf(context).languageCode);

  @override
  void initState() {
    super.initState();
    _controller = VoiceLabController(inventoryLoader: widget.inventoryLoader);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_controller.init(_texts));
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _statusText(VoiceLabTexts texts) {
    if (_controller.errorDetail != null) {
      return texts.micError(_controller.errorDetail!);
    }
    if (_controller.isRecording) {
      return _controller.speaking
          ? texts.speechDetectedStatus
          : texts.listeningStatus;
    }
    return _controller.statusOverride ?? texts.checkingModels;
  }

  @override
  Widget build(BuildContext context) {
    final texts = _texts;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(texts.pageTitle)),
        body: SafeArea(
          child: VoiceLabBody(
            texts: texts,
            inventory: _controller.inventory,
            loadTimeMs: _controller.loadTimeMs,
            rss: _controller.rss,
            statusText: _statusText(texts),
            isSpeaking: _controller.speaking,
            isReady: _controller.isReady,
            isRecording: _controller.isRecording,
            micDenied: _controller.micDenied,
            micPermanentlyDenied: _controller.micPermanent,
            entries: _controller.entries,
            onRequestMic: () => _controller.checkMic(true),
            onOpenSettings: openAppSettings,
            onToggleRecording: () => _controller.toggleRecording(texts),
          ),
        ),
      ),
    );
  }
}
