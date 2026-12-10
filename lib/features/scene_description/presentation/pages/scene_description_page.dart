import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/accessibility/semantics_extension.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/errors/messages/error_message_mapper.dart';
import '../../../../core/widgets/screen_scaffold.dart';
import '../cubit/scene_description_cubit.dart';
import '../cubit/scene_description_state.dart';
import '../texts/scene_description_texts.dart';
import '../texts/scene_description_texts_lookup.dart';

class SceneDescriptionPage extends StatefulWidget {
  const SceneDescriptionPage({super.key, this.autoStart = true});

  /// Opens the camera as soon as the screen shows
  final bool autoStart;

  @override
  State<SceneDescriptionPage> createState() => _SceneDescriptionPageState();
}

class _SceneDescriptionPageState extends State<SceneDescriptionPage> {
  @override
  void initState() {
    super.initState();
    if (!widget.autoStart) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<SceneDescriptionCubit>().describe();
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final texts = sceneDescriptionTextsFor(lang);
    return ScreenScaffold(
      title: texts.title,
      child: Padding(
        padding: AppDimens.pagePadding,
        child: BlocBuilder<SceneDescriptionCubit, SceneDescriptionState>(
          builder: (context, state) => switch (state.stage) {
            SceneStage.idle => _Idle(texts: texts),
            SceneStage.capturing ||
            SceneStage.describing => _Loading(texts: texts),
            SceneStage.done => _Done(texts: texts, state: state),
            SceneStage.failed => _Failed(
              texts: texts,
              message: const ErrorMessageMapper().map(
                state.failure!,
                languageCode: lang,
              ),
            ),
          },
        ),
      ),
    );
  }
}

const Size _buttonSize = Size.fromHeight(AppDimens.buttonHeight);

class _Idle extends StatelessWidget {
  const _Idle({required this.texts});

  final SceneDescriptionTexts texts;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: Center(
          child: Text(
            texts.idleHint,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      ),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: _buttonSize),
        onPressed: context.read<SceneDescriptionCubit>().describe,
        child: Text(texts.describeButton),
      ),
    ],
  );
}

class _Loading extends StatelessWidget {
  const _Loading({required this.texts});

  final SceneDescriptionTexts texts;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: AppDimens.itemGap),
              Semantics(
                liveRegion: true,
                child: Text(
                  texts.describing,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
        ),
      ),
      OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: _buttonSize),
        onPressed: context.read<SceneDescriptionCubit>().cancel,
        child: Text(texts.cancel),
      ),
    ],
  );
}

class _Done extends StatelessWidget {
  const _Done({required this.texts, required this.state});

  final SceneDescriptionTexts texts;
  final SceneDescriptionState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SceneDescriptionCubit>();
    final result = state.result!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    result.description,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                if (result.detectedObjects.isNotEmpty) ...[
                  const SizedBox(height: AppDimens.itemGap),
                  Text(
                    texts.objectsLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ).asHeader(),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final name in result.detectedObjects)
                        Chip(label: Text(name)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppDimens.itemGap),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: _buttonSize),
          onPressed: cubit.describe,
          child: Text(texts.describeAgain),
        ),
        const SizedBox(height: AppDimens.itemGap),
        OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: _buttonSize),
          onPressed: cubit.repeat,
          child: Text(texts.repeat),
        ),
      ],
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.texts, required this.message});

  final SceneDescriptionTexts texts;
  final String message;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: Center(
          child: Semantics(
            liveRegion: true,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
      ),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: _buttonSize),
        onPressed: context.read<SceneDescriptionCubit>().describe,
        child: Text(texts.retry),
      ),
    ],
  );
}
