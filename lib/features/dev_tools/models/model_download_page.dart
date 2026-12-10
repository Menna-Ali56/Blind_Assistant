import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_dimens.dart';
import '../../../core/di/injector.dart';
import '../../../core/errors/messages/error_message_mapper.dart';
import '../../../core/models/model_download_cubit.dart';
import '../../../core/models/model_repository.dart';
import '../../../core/widgets/screen_scaffold.dart';

/// Debug screen to try the download flow
class ModelDownloadPage extends StatelessWidget {
  const ModelDownloadPage({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final ar = lang == 'ar';
    return BlocProvider(
      create: (_) =>
          ModelDownloadCubit(sl<ModelRepository>(), 'currency')..check(),
      child: ScreenScaffold(
        title: ar ? 'تحميل الموديل' : 'Model download',
        child: BlocBuilder<ModelDownloadCubit, ModelDownloadState>(
          builder: (context, state) {
            final cubit = context.read<ModelDownloadCubit>();
            final message = switch (state.stage) {
              ModelStage.idle ||
              ModelStage.checking => ar ? 'جارٍ الفحص' : 'Checking',
              ModelStage.available =>
                ar ? 'يوجد إصدار للتحميل' : 'A version is available',
              ModelStage.downloading =>
                '${ar ? 'جارٍ التحميل' : 'Downloading'} '
                    '${(state.progress * 100).round()}%',
              ModelStage.ready => ar ? 'الموديل جاهز' : 'Model is ready',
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
                      child: Text(ar ? 'إلغاء' : 'Cancel'),
                    ),
                  ],
                  if (state.stage == ModelStage.available)
                    FilledButton(
                      onPressed: cubit.download,
                      child: Text(ar ? 'تحميل' : 'Download'),
                    ),
                  if (state.stage == ModelStage.failed)
                    FilledButton(
                      onPressed: cubit.check,
                      child: Text(ar ? 'إعادة المحاولة' : 'Retry'),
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
