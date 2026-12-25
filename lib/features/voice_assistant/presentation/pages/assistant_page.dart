import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/output/output.dart';
import '../../../permissions/domain/entities/access_status.dart';
import '../../../permissions/domain/repositories/permission_repository.dart';
import '../../domain/interaction/voice_interaction_state.dart';
import '../../domain/interaction/voice_phase.dart';
import '../constants/assistant_dimens.dart';
import '../cubit/voice_interaction_cubit.dart';
import '../microphone_permission.dart';
import '../texts/voice_assistant_texts_lookup.dart';
import '../widgets/assistant_header.dart';
import '../widgets/assistant_mic_button.dart';
import '../widgets/assistant_status_text.dart';
import '../widgets/microphone_dialog.dart';

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key});

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  static const String _speechKey = 'assistant_permission';

  late final VoiceInteractionCubit _voice;
  late final MicrophonePermission _microphone;

  String? _permissionMessage;

  @override
  void initState() {
    super.initState();
    _voice = sl<VoiceInteractionCubit>();
    _microphone = MicrophonePermission(sl<PermissionRepository>());
    _startStandby();
  }

  @override
  void dispose() {
    _voice
      ..cancel()
      ..stopStandby();
    super.dispose();
  }

  Future<void> _startStandby() async {
    if (!_voice.canStandby) return;
    final status = await _microphone.current();
    if (mounted && status != null && status.isGranted) _voice.startStandby();
  }

  Future<void> _onTap() async {
    // stopping needs no permission check
    if (_voice.state.phase != VoicePhase.idle) {
      _voice.tap();
      return;
    }
    if (!await _hasMicrophone() || !mounted) return;
    setState(() => _permissionMessage = null);
    _voice
      ..startStandby()
      ..tap();
  }

  Future<bool> _hasMicrophone() async {
    var status = await _microphone.current();
    if (!mounted) return false;
    if (status != null && status.isBlocked) {
      if (await showMicrophoneDialog(context)) {
        await _microphone.openSettings();
      }
      return false;
    }
    if (status != null && !status.isGranted) {
      status = await _microphone.request();
    }
    if (!mounted) return false;
    if (status != null && status.isGranted) return true;
    final texts = voiceAssistantTextsFor(
      Localizations.localeOf(context).languageCode,
    );
    final message = switch (status) {
      null => texts.microphoneUnavailable,
      AccessStatus.blocked => texts.permissionBlockedBanner,
      _ => texts.permissionDeniedBanner,
    };
    setState(() => _permissionMessage = message);
    _say(message);
    return false;
  }

  void _say(String message) => sl<OutputCoordinator>().submit(
    OutputMessage(
      text: message,
      languageCode: Localizations.localeOf(context).languageCode,
      priority: OutputPriority.reply,
      key: _speechKey,
      ownerId: _speechKey,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final texts = voiceAssistantTextsFor(languageCode);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: texts.pageTitle,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: AssistantDimens.pagePadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AssistantHeader(texts: texts),
                const SizedBox(height: AssistantDimens.sectionGap),
                BlocBuilder<VoiceInteractionCubit, VoiceInteractionState>(
                  bloc: _voice,
                  builder: (context, state) => Column(
                    children: [
                      AssistantMicButton(
                        phase: state.phase,
                        texts: texts,
                        onTap: _onTap,
                      ),
                      const SizedBox(height: AssistantDimens.titleToDetailsGap),
                      AssistantStatusText(
                        state: state,
                        texts: texts,
                        languageCode: languageCode,
                        permissionMessage: _permissionMessage,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
