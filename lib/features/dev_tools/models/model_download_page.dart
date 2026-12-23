import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_dimens.dart';
import '../../../core/di/injector.dart';
import '../../../core/errors/messages/error_message_mapper.dart';
import '../../../core/models/model_download_cubit.dart';
import '../../../core/models/model_repository.dart';
import '../../../core/widgets/screen_scaffold.dart';
import '../texts/dev_tools_texts_lookup.dart';

/// Debug screen to try the download flow
class ModelDownloadPage extends StatelessWidget {
  const ModelDownloadPage({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final texts = devToolsTextsFor(lang);
    return BlocProvider(
      create: (_) =>
          ModelDownloadCubit(sl<ModelRepository>(), 'currency')..check(),
      child: ScreenScaffold(
        title: texts.modelsTitle,
        child: BlocBuilder<ModelDownloadCubit, ModelDownloadState>(
          builder: (context, state) {
            final cubit = context.read<ModelDownloadCubit>();
            final message = switch (state.stage) {
              ModelStage.idle || ModelStage.checking => texts.modelChecking,
              ModelStage.available => texts.modelAvailable,
              ModelStage.downloading =>
                '${texts.modelDownloading} '
                    '${(state.progress * 100).round()}%',
              ModelStage.ready => texts.modelReady,
              ModelStage.failed => const ErrorMessageMapper().map(
                state.failure!,
                languageCode: lang,
              ),
            };
            return Padding(
              padding: AppDimens.pagePadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(liveRegion: true, child: Text(message)),
                  const SizedBox(height: AppDimens.itemGap),
                  if (state.stage == ModelStage.downloading) ...[
                    LinearProgressIndicator(value: state.progress),
                    TextButton(
                      onPressed: cubit.cancel,
                      child: Text(texts.cancel),
                    ),
                  ],
                  if (state.stage == ModelStage.available)
                    FilledButton(
                      onPressed: cubit.download,
                      child: Text(texts.download),
                    ),
                  if (state.stage == ModelStage.failed)
                    FilledButton(
                      onPressed: cubit.check,
                      child: Text(texts.retry),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
