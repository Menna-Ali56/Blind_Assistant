import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/errors/errors.dart';
import '../../../permissions/domain/entities/permission_kind.dart';
import '../../../permissions/domain/repositories/permission_repository.dart';
import '../../domain/interaction/voice_interaction_state.dart';
import '../../domain/interaction/voice_phase.dart';
import '../constants/assistant_dimens.dart';
import '../cubit/voice_interaction_cubit.dart';
import '../texts/voice_assistant_texts.dart';
import '../texts/voice_assistant_texts_lookup.dart';

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key});

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  late final VoiceInteractionCubit _voice;
  late final PermissionRepository _permissionRepository;

  String? _permissionMessage;

  @override
  void initState() {
    super.initState();
    _voice = sl<VoiceInteractionCubit>();
    _permissionRepository = sl<PermissionRepository>();
    _startStandbyIfAllowed();
  }

  @override
  void dispose() {
    _voice
      ..cancel()
      ..stopStandby();
    super.dispose();
  }

  Future<void> _startStandbyIfAllowed() async {
    final status = await _permissionRepository.statusOf(
      PermissionKind.microphone,
    );
    if (status.isGranted && mounted) _voice.startStandby();
  }

  Future<void> _onTap() async {
    // Stopping needs no permission check.
    if (_voice.state.phase != VoicePhase.idle) {
      _voice.tap();
      return;
    }
    final permitted = await _ensureMicrophonePermission();
    if (!permitted || !mounted) return;
    setState(() => _permissionMessage = null);
    _voice
      ..startStandby()
      ..tap();
  }

  Future<bool> _ensureMicrophonePermission() async {
    var status = await _permissionRepository.statusOf(
      PermissionKind.microphone,
    );

    if (!status.isGranted) {
      if (status.isBlocked) {
        if (!mounted) return false;
        final openSettings = await _showPermissionDialog();
        if (openSettings) {
          await _permissionRepository.openSettings();
        }
        return false;
      }

      status = await _permissionRepository.request(PermissionKind.microphone);
    }

    if (status.isGranted) return true;

    if (mounted) {
      final texts = voiceAssistantTextsFor(
        Localizations.localeOf(context).languageCode,
      );
      setState(() {
        _permissionMessage = status.isBlocked
            ? texts.permissionBlockedBanner
            : texts.permissionDeniedBanner;
      });
    }
    return false;
  }

  Future<bool> _showPermissionDialog() async {
    final texts = voiceAssistantTextsFor(
      Localizations.localeOf(context).languageCode,
    );
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(texts.permissionDialogTitle),
            content: Text(texts.permissionDialogBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(texts.notNow),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(texts.openSettings),
              ),
            ],
          ),
        ) ??
        false;
  }

  String _title(VoiceInteractionState state, VoiceAssistantTexts texts) =>
      switch (state.phase) {
        VoicePhase.idle => texts.phaseIdleTitle,
        VoicePhase.listening => texts.phaseListeningTitle,
        VoicePhase.processing => texts.phaseProcessingTitle,
        VoicePhase.speaking =>
          state.failure == null
              ? texts.phaseSpeakingTitle
              : texts.phaseErrorTitle,
      };

  String _details(
    VoiceInteractionState state,
    VoiceAssistantTexts texts,
    String languageCode,
  ) {
    final failure = state.failure;
    return switch (state.phase) {
      VoicePhase.idle =>
        _permissionMessage ??
            (state.standby ? texts.idleStandbyHint : texts.idleTapHint),
      VoicePhase.listening => texts.listeningHint,
      VoicePhase.processing => texts.processingHint,
      VoicePhase.speaking =>
        failure == null
            ? texts.speakingHint
            : ErrorPresentation.from(
                failure,
                languageCode: languageCode,
                messages: const ErrorMessageMapper(),
              ).spoken,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final texts = voiceAssistantTextsFor(languageCode);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: AssistantDimens.pagePadding,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      constraints.maxHeight -
                      AssistantDimens.verticalPaddingTotal,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      texts.eyebrow,
                      style: textTheme.labelLarge?.copyWith(
                        color: colors.primary,
                        letterSpacing: AssistantDimens.eyebrowTracking,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AssistantDimens.tinyGap),
                    Text(texts.pageTitle, style: textTheme.headlineMedium),
                    const SizedBox(height: AssistantDimens.headerToGreetingGap),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: AssistantDimens.avatarRadius,
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                          child: const Icon(
                            Icons.visibility_outlined,
                            size: AssistantDimens.avatarIconSize,
                          ),
                        ),
                        const SizedBox(width: AssistantDimens.avatarGap),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(
                              AssistantDimens.bubblePadding,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surfaceContainer,
                              borderRadius: BorderRadius.circular(
                                AssistantDimens.bubbleRadius,
                              ),
                              border: Border.all(color: colors.outlineVariant),
                            ),
                            child: Text(
                              texts.greeting,
                              style: textTheme.bodyLarge,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AssistantDimens.smallGap),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: AssistantDimens.waveIndent,
                      ),
                      child: Icon(
                        Icons.graphic_eq,
                        color: colors.primary,
                        size: AssistantDimens.waveIconSize,
                        semanticLabel: texts.pageTitle,
                      ),
                    ),
                    const SizedBox(height: AssistantDimens.sectionGap),
                    Center(
                      child:
                          BlocBuilder<
                            VoiceInteractionCubit,
                            VoiceInteractionState
                          >(
                            bloc: _voice,
                            builder: (context, state) {
                              final idle = state.phase == VoicePhase.idle;
                              final listening =
                                  state.phase == VoicePhase.listening;
                              final working =
                                  state.phase == VoicePhase.processing;
                              return Column(
                                children: [
                                  Semantics(
                                    button: true,
                                    label: idle
                                        ? texts.startRecordingLabel
                                        : texts.stopAssistantLabel,
                                    hint: idle
                                        ? texts.startRecordingHint
                                        : texts.stopAssistantHint,
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: _onTap,
                                      child: Container(
                                        width: AssistantDimens.outerRingSize,
                                        height: AssistantDimens.outerRingSize,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: colors.primary.withValues(
                                            alpha:
                                                AssistantDimens.outerRingAlpha,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Container(
                                          width: AssistantDimens.middleRingSize,
                                          height:
                                              AssistantDimens.middleRingSize,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: colors.surfaceContainer,
                                            border: Border.all(
                                              color: colors.primary.withValues(
                                                alpha: AssistantDimens
                                                    .middleRingAlpha,
                                              ),
                                              width: AssistantDimens
                                                  .ringBorderWidth,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Container(
                                            width:
                                                AssistantDimens.innerButtonSize,
                                            height:
                                                AssistantDimens.innerButtonSize,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: listening
                                                  ? colors.error
                                                  : colors.primary,
                                            ),
                                            child: Center(
                                              child: working
                                                  ? SizedBox(
                                                      width: AssistantDimens
                                                          .loaderSize,
                                                      height: AssistantDimens
                                                          .loaderSize,
                                                      child:
                                                          CircularProgressIndicator(
                                                            color: colors
                                                                .onPrimary,
                                                          ),
                                                    )
                                                  : Icon(
                                                      idle
                                                          ? Icons
                                                                .mic_none_rounded
                                                          : Icons.stop_rounded,
                                                      size: AssistantDimens
                                                          .micIconSize,
                                                      color: colors.onPrimary,
                                                    ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: AssistantDimens.titleToDetailsGap,
                                  ),
                                  Text(
                                    _title(state, texts),
                                    style: textTheme.headlineSmall,
                                  ),
                                  const SizedBox(
                                    height: AssistantDimens.tinyGap,
                                  ),
                                  Text(
                                    _details(state, texts, languageCode),
                                    textAlign: TextAlign.center,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                    ),
                    const SizedBox(height: AssistantDimens.bottomSpacer),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
